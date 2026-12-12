//
//  bridge.cpp
//  Guava
//
//  Created by Jarrod Norwell on 2/7/2026.
//

#include "bridge.h"
#include "mesence.h"

#include "Shared/EmuSettings.h"
#include "Shared/MessageManager.h"
#include "Shared/SaveStateManager.h"
#include "Utilities/FolderUtilities.h"

#include <atomic>
#include <chrono>
#include <condition_variable>
#include <filesystem>
#include <mutex>
#include <thread>

#define SDL_MAIN_HANDLED
#include <SDL3/SDL.h>
#include <SDL3/SDL_main.h>

#include "Guava-Swift.h"
using namespace Guava;

struct cntnr_g {
    GuavaCommon guavaCommon{GuavaCommon::init()};
    GuavaSystem guavaSystem{GuavaSystem::init()};
    
    std::unique_ptr<Emulator> emulator;
    std::unique_ptr<PCEInput> input;
    std::unique_ptr<iOSRenderer> renderer;
    std::unique_ptr<iOSSink> sink;
    
    PcEngineConfig config;
    
    std::condition_variable_any cv;
    std::mutex mutex;
    std::atomic<bool> paused, running;
    std::jthread thread;
    
    uint32_t height, width;
    
    std::filesystem::path guava_path, debugger_path, firmware_path;
    std::filesystem::path hd_packs_path, recent_games_path, saves_path;
    std::filesystem::path save_states_path, screenshots_path, system_data_path;
} cntnr_g;

void guava::print_about(void) {
    printf("Welcome to Guava\n");
    printf("PE Engine emulation provided by MesenCE\n");
}

void guava::initialize_paths(void) {
    auto guavaDirectoryURL{cntnr_g.guavaCommon.getGuavaDirectoryURL()};
    if (guavaDirectoryURL.isSome()) {
        auto guava_path{std::filesystem::path{guavaDirectoryURL.get()}};
        
        cntnr_g.guava_path = guava_path;
        cntnr_g.debugger_path = guava_path / "debugger";
        cntnr_g.firmware_path = guava_path / "firmware";
        cntnr_g.hd_packs_path = guava_path / "hd_packs";
        cntnr_g.recent_games_path = guava_path / "recent_games";
        cntnr_g.saves_path = guava_path / "saves";
        cntnr_g.save_states_path = guava_path / "save_states";
        cntnr_g.screenshots_path = guava_path / "screenshots";
        cntnr_g.system_data_path = guava_path / "system_data";
    }
}

void guava::initialize_system(void) {
    auto mm{std::make_unique<iOSMessageManager>()};
    MessageManager::SetOptions(false, true);
    MessageManager::RegisterMessageManager(mm.get());
    
    cntnr_g.emulator = std::make_unique<Emulator>();
    cntnr_g.emulator->Initialize(false);
    
    cntnr_g.input = std::make_unique<PCEInput>();
    cntnr_g.renderer = std::make_unique<iOSRenderer>(cntnr_g.emulator, 256, 239);
    cntnr_g.sink = std::make_unique<iOSSink>(cntnr_g.emulator, 48000);
    
    cntnr_g.config = cntnr_g.emulator->GetSettings()->GetPcEngineConfig();
    for (int i = 0; i < 6; i++)
        cntnr_g.config.ChannelVol[i] = 100;
    memcpy(cntnr_g.config.Palette, pce::kPcePalette, sizeof(pce::kPcePalette));
    cntnr_g.config.Overscan.Top = pce::kPceOverscanTop;
    cntnr_g.config.Overscan.Left = pce::kPceOverscanLeft;
    cntnr_g.config.Overscan.Right = pce::kPceOverscanRight;
    cntnr_g.config.Port1.Type = ControllerType::PceController;
    cntnr_g.emulator->GetSettings()->SetPcEngineConfig(cntnr_g.config);
}


void guava::destroy_system(void) {
    guava::initialize_system();
}


void guava::insert_disc(std::string path) {
    FolderUtilities::SetHomeFolder(cntnr_g.guava_path.string());
    FolderUtilities::SetFolderOverrides({}, {}, {}, cntnr_g.system_data_path);
    
    cntnr_g.emulator->LoadRom({path}, {});
    cntnr_g.emulator->RegisterInputProvider(cntnr_g.input.get());
}


bool guava::is_paused(bool change, bool set_paused) {
    if (change)
        cntnr_g.paused.store(set_paused);
    
    if (change)
        set_paused ? cntnr_g.emulator->Pause() : cntnr_g.emulator->Resume();
    
    if (change && !set_paused)
        cntnr_g.cv.notify_one();
    
    return cntnr_g.paused.load();
}

bool guava::is_running(bool change, bool set_running) {
    if (change)
        cntnr_g.running.store(set_running);
    return cntnr_g.running.load();
}


void guava::start(void) {
    cntnr_g.thread = std::jthread([&](std::stop_token token) {
        using namespace std::chrono;
        
        const auto frameDuration = duration<double>(1.0 / 60.0);
        
        while (!token.stop_requested()) {
            {
                std::unique_lock lock(cntnr_g.mutex);
                cntnr_g.cv.wait(lock, token, []() {
                    return !cntnr_g.paused.load();
                });
                
                if (token.stop_requested())
                    break;
            }
            
            auto frameStart = steady_clock::now();
            
            std::vector<uint32_t> data{0};
            if (cntnr_g.renderer->GetFrameIfReady(data, cntnr_g.height, cntnr_g.width))
                guava::video_callback(guava::context, data.data(), 0);

            // Limit FPS
            auto frameEnd = steady_clock::now();
            auto elapsed = frameEnd - frameStart;
            if (elapsed < frameDuration)
                std::this_thread::sleep_for(frameDuration - elapsed);
        }
    });
}

void guava::stop(void) {
    cntnr_g.emulator->Stop(false, true);
    cntnr_g.sink->Stop();
    
    cntnr_g.thread.request_stop();
    if (cntnr_g.thread.joinable())
        cntnr_g.thread.join();
    
    cntnr_g.paused.store(false);
    cntnr_g.running.store(false);
}


int guava::framebuffer_height(void) {
    return cntnr_g.height;
}

int guava::framebuffer_width(void) {
    return cntnr_g.width;
}


void guava::audio_buffer_callback(guava::AudioVideoBufferCallback callback) {
    guava::audio_callback = callback;
}

void guava::video_buffer_callback(guava::AudioVideoBufferCallback callback) {
    guava::video_callback = callback;
}


void guava::press_button(uint32_t button) {
    cntnr_g.input->keys |= button;
}

void guava::release_button(uint32_t button) {
    cntnr_g.input->keys &= ~button;
}


void guava::set_context(void* context) {
    guava::context = context;
}


bool guava::save_state_exists(int index) {
    if (const auto& save_state_manager = cntnr_g.emulator->GetSaveStateManager()) {
        const auto& path{save_state_manager->GetSaveStatePath(index)};
        return std::filesystem::exists(path) && std::filesystem::file_size(path) > 0;
    } return false;
}

std::string guava::save_state_path(int index) {
    if (const auto& save_state_manager = cntnr_g.emulator->GetSaveStateManager()) {
        return save_state_manager->GetSaveStatePath(index);
    } return {};
}

void guava::load_state(int index) {
    if (const auto& save_state_manager = cntnr_g.emulator->GetSaveStateManager())
        save_state_manager->LoadState(index);
}

void guava::save_state(int index) {
    if (const auto& save_state_manager = cntnr_g.emulator->GetSaveStateManager())
        save_state_manager->SaveState(index);
}
