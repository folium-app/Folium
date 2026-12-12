//
//  mesence.h
//  MesenCE
//
//  Created by Jarrod Norwell on 9/9/2026.
//

#pragma once

#include "Emulator.h"
#include "SMS/Input/ColecoVisionController.h"
#include "Gameboy/Input/GbController.h"
#include "GBA/Input/GbaController.h"
#include "NES/Input/NesController.h"
#include "PCE/Input/PceController.h"
#include "SNES/Input/SnesController.h"
#include "WS/Input/WsController.h"
#include "Shared/Audio/BaseSoundManager.h"
#include "Shared/Interfaces/IInputProvider.h"
#include "Shared/Interfaces/IMessageManager.h"
#include "Shared/Interfaces/IRenderingDevice.h"

#include <memory>

#include <SDL3/SDL.h>

struct nes {
    static constexpr uint32_t kNesOverscanLeft = 8;
    static constexpr uint32_t kNesPalette2C02[64] = {
        0xFF666666, 0xFF002A88, 0xFF1412A7, 0xFF3B00A4, 0xFF5C007E, 0xFF6E0040, 0xFF6C0600, 0xFF561D00,
        0xFF333500, 0xFF0B4800, 0xFF005200, 0xFF004F08, 0xFF00404D, 0xFF000000, 0xFF000000, 0xFF000000,
        0xFFADADAD, 0xFF155FD9, 0xFF4240FF, 0xFF7527FE, 0xFFA01ACC, 0xFFB71E7B, 0xFFB53120, 0xFF994E00,
        0xFF6B6D00, 0xFF388700, 0xFF0C9300, 0xFF008F32, 0xFF007C8D, 0xFF000000, 0xFF000000, 0xFF000000,
        0xFFFFFEFF, 0xFF64B0FF, 0xFF9290FF, 0xFFC676FF, 0xFFF36AFF, 0xFFFE6ECC, 0xFFFE8170, 0xFFEA9E22,
        0xFFBCBE00, 0xFF88D800, 0xFF5CE430, 0xFF45E082, 0xFF48CDDE, 0xFF4F4F4F, 0xFF000000, 0xFF000000,
        0xFFFFFEFF, 0xFFC0DFFF, 0xFFD3D2FF, 0xFFE8C8FF, 0xFFFBC2FF, 0xFFFEC4EA, 0xFFFECCC5, 0xFFF7D8A5,
        0xFFE4E594, 0xFFCFEF96, 0xFFBDF4AB, 0xFFB3F3CC, 0xFFB5EBF2, 0xFFB8B8B8, 0xFF000000, 0xFF000000
    };
};

struct pce {
    static constexpr uint32_t kPceOverscanTop = 3;
    static constexpr uint32_t kPceOverscanLeft = 18;
    static constexpr uint32_t kPceOverscanRight = 18;
    static constexpr uint32_t kPcePalette[512] = {
        0xFF000000, 0xFF000016, 0xFF040235, 0xFF01004B, 0xFF07046A, 0xFF050180, 0xFF0B069F, 0xFF0903B5, 0xFF1A0003, 0xFF200521, 0xFF1E0237, 0xFF240756, 0xFF22046C, 0xFF28098B, 0xFF2506A1, 0xFF2B0BC0, 0xFF3D080D, 0xFF3B0524, 0xFF400A42, 0xFF3E0759, 0xFF440C77, 0xFF42098D, 0xFF480EAC, 0xFF450BC2, 0xFF570910, 0xFF550526, 0xFF5B0A45, 0xFF59075B, 0xFF5E0C7A, 0xFF5C0990, 0xFF620EAF, 0xFF600BC5, 0xFF720913, 0xFF770E31, 0xFF750B48, 0xFF7B1066, 0xFF790C7C, 0xFF7F119B, 0xFF7C0EB1, 0xFF8213D0, 0xFF94111E, 0xFF920E34, 0xFF981352, 0xFF951069, 0xFF9B1587, 0xFF99129E, 0xFF9F17BC, 0xFF9D13D2, 0xFFAE1120, 0xFFAC0E36, 0xFFB21355, 0xFFB0106B, 0xFFB6158A, 0xFFB312A0, 0xFFB917BF, 0xFFB714D5, 0xFFC91123, 0xFFCF1641, 0xFFCC1358, 0xFFD21876, 0xFFD0158C, 0xFFD61AAB, 0xFFD417C1, 0xFFDA1CE0, 0xFF092408, 0xFF07211E, 0xFF0D263D, 0xFF0A2353, 0xFF102872, 0xFF0E2588, 0xFF142AA7, 0xFF1127BD, 0xFF23240B, 0xFF212121, 0xFF27263F, 0xFF252356, 0xFF2A2874, 0xFF28258B, 0xFF2E2AA9, 0xFF2C27BF, 0xFF3E240D, 0xFF43292C, 0xFF412642, 0xFF472B61, 0xFF452877, 0xFF4B2D95, 0xFF482AAC, 0xFF4E2FCA, 0xFF602C18, 0xFF5E292E, 0xFF642E4D, 0xFF612B63, 0xFF673082, 0xFF652D98, 0xFF6B32B7, 0xFF692FCD, 0xFF7A2D1B, 0xFF782931, 0xFF7E2E50, 0xFF7C2B66, 0xFF823084, 0xFF7F2D9B, 0xFF8532B9, 0xFF832FD0, 0xFF952D1D, 0xFF9B323C, 0xFF982F52, 0xFF9E3471, 0xFF9C3087, 0xFFA236A6, 0xFFA032BC, 0xFFA637DA, 0xFFB73528, 0xFFB5323E, 0xFFBB375D, 0xFFB93473, 0xFFBF3992, 0xFFBC36A8, 0xFFC23BC7, 0xFFC038DD, 0xFFD2352B, 0xFFCF3241, 0xFFD53760, 0xFFD33476, 0xFFD93994, 0xFFD736AB, 0xFFDC3BC9, 0xFFDA38E0, 0xFF0A4008, 0xFF0F4526, 0xFF0D423D, 0xFF13475B, 0xFF114471, 0xFF174990, 0xFF1445A6, 0xFF1A4AC5, 0xFF2C4813, 0xFF2A4529, 0xFF304A47, 0xFF2D475E, 0xFF334C7C, 0xFF314993, 0xFF2F46A9, 0xFF354BC7, 0xFF464815, 0xFF44452B, 0xFF4A4A4A, 0xFF484760, 0xFF4E4C7F, 0xFF4B4995, 0xFF514EB4, 0xFF4F4BCA, 0xFF614818, 0xFF674D36, 0xFF644A4D, 0xFF6A4F6B, 0xFF684C81, 0xFF6E51A0, 0xFF6C4EB6, 0xFF7253D5, 0xFF835123, 0xFF814D39, 0xFF875257, 0xFF854F6E, 0xFF8B548C, 0xFF8851A3, 0xFF864EB9, 0xFF8C53D7, 0xFF9E5125, 0xFF9B4D3C, 0xFFA1535A, 0xFF9F4F70, 0xFFA5548F, 0xFFA351A5, 0xFFA856C4, 0xFFA653DA, 0xFFB85128, 0xFFBE5646, 0xFFBC535D, 0xFFC1587B, 0xFFBF5592, 0xFFC55AB0, 0xFFC356C6, 0xFFC95CE5, 0xFFDA5933, 0xFFD85649, 0xFFDE5B68, 0xFFDC587E, 0xFFD95594, 0xFFDF5AB3, 0xFFDD57C9, 0xFFE35CE8, 0xFF126410, 0xFF106126, 0xFF166645, 0xFF14625B, 0xFF1A6779, 0xFF176490, 0xFF1D69AE, 0xFF1B66C5, 0xFF2D6412, 0xFF336931, 0xFF306647, 0xFF366B66, 0xFF34687C, 0xFF3A6D9B, 0xFF3869B1, 0xFF3E6FCF, 0xFF476415, 0xFF4D6933, 0xFF4B664A, 0xFF516B68, 0xFF4E687F, 0xFF546D9D, 0xFF526AB3, 0xFF586FD2, 0xFF6A6C20, 0xFF676936, 0xFF6D6E55, 0xFF6B6B6B, 0xFF717089, 0xFF6F6DA0, 0xFF7472BE, 0xFF726FD5, 0xFF846C22, 0xFF8A7141, 0xFF886E57, 0xFF8D7376, 0xFF8B708C, 0xFF9175AB, 0xFF8F72C1, 0xFF9577DF, 0xFF9E6C25, 0xFFA47144, 0xFFA26E5A, 0xFFA87378, 0xFFA6708F, 0xFFAB75AD, 0xFFA972C4, 0xFFAF77E2, 0xFFC17530, 0xFFBE7246, 0xFFC47765, 0xFFC2737B, 0xFFC8799A, 0xFFC675B0, 0xFFCC7ACE, 0xFFC977E5, 0xFFDB7532, 0xFFE17A51, 0xFFDF7767, 0xFFE57C86, 0xFFE2799C, 0xFFE87EBB, 0xFFE67BD1, 0xFFEC80F0, 0xFF137F0F, 0xFF19842E, 0xFF178144, 0xFF1D8663, 0xFF1A8379, 0xFF208898, 0xFF1E85AE, 0xFF248ACD, 0xFF36881A, 0xFF338531, 0xFF398A4F, 0xFF378665, 0xFF3D8C84, 0xFF3B889A, 0xFF418DB9, 0xFF3E8ACF, 0xFF50881D, 0xFF568D3B, 0xFF548A52, 0xFF598F70, 0xFF578C87, 0xFF5D91A5, 0xFF5B8EBB, 0xFF6193DA, 0xFF6A8820, 0xFF708D3E, 0xFF6E8A54, 0xFF748F73, 0xFF728C89, 0xFF7791A8, 0xFF758EBE, 0xFF7B93DD, 0xFF8D902A, 0xFF8B8D41, 0xFF90925F, 0xFF8E8F76, 0xFF949494, 0xFF9291AA, 0xFF9896C9, 0xFF9593DF, 0xFFA7902D, 0xFFAD954C, 0xFFAB9262, 0xFFB19780, 0xFFAE9497, 0xFFB499B5, 0xFFB296CC, 0xFFB89BEA, 0xFFC19030, 0xFFC7964E, 0xFFC59264, 0xFFCB9783, 0xFFC99499, 0xFFCF99B8, 0xFFCC96CE, 0xFFD29BED, 0xFFE4993A, 0xFFE29651, 0xFFE89B6F, 0xFFE59886, 0xFFEB9DA4, 0xFFE999BA, 0xFFEF9ED9, 0xFFED9BEF, 0xFF1CA317, 0xFF22A836, 0xFF20A54C, 0xFF26AA6B, 0xFF23A781, 0xFF29ACA0, 0xFF27A9B6, 0xFF25A6CC, 0xFF36A31A, 0xFF3CA939, 0xFF3AA54F, 0xFF40AA6D, 0xFF3EA784, 0xFF43ACA2, 0xFF41A9B9, 0xFF47AED7, 0xFF59AC25, 0xFF57A93B, 0xFF5CAE5A, 0xFF5AAB70, 0xFF60B08F, 0xFF5EACA5, 0xFF64B2C3, 0xFF61AEDA, 0xFF73AC28, 0xFF79B146, 0xFF77AE5C, 0xFF7DB37B, 0xFF7AB091, 0xFF78ADA8, 0xFF7EB2C6, 0xFF7CAEDC, 0xFF8DAC2A, 0xFF93B149, 0xFF91AE5F, 0xFF97B37E, 0xFF95B094, 0xFF9BB5B2, 0xFF98B2C9, 0xFF9EB7E7, 0xFFB0B435, 0xFFAEB14B, 0xFFB4B66A, 0xFFB1B380, 0xFFB7B89F, 0xFFB5B5B5, 0xFFBBBAD4, 0xFFB9B7EA, 0xFFCAB438, 0xFFD0B956, 0xFFCEB66C, 0xFFD4BB8B, 0xFFD2B8A1, 0xFFCFB5B8, 0xFFD5BAD6, 0xFFD3B7EC, 0xFFE5B53A, 0xFFEBBA59, 0xFFE8B66F, 0xFFEEBB8E, 0xFFECB8A4, 0xFFF2BDC2, 0xFFF0BAD9, 0xFFF5BFF7, 0xFF25C71F, 0xFF23C436, 0xFF28C954, 0xFF26C66B, 0xFF2CCB89, 0xFF2AC89F, 0xFF30CDBE, 0xFF2DCAD4, 0xFF3FC722, 0xFF3DC438, 0xFF43C957, 0xFF40C66D, 0xFF46CB8C, 0xFF44C8A2, 0xFF4ACDC1, 0xFF48CAD7, 0xFF59C825, 0xFF5FCD43, 0xFF5DC959, 0xFF63CF78, 0xFF61CB8E, 0xFF67D0AD, 0xFF64CDC3, 0xFF6AD2E2, 0xFF7CD02F, 0xFF7ACD46, 0xFF80D264, 0xFF7DCF7B, 0xFF83D499, 0xFF81D1AF, 0xFF87D6CE, 0xFF85D2E4, 0xFF96D032, 0xFF94CD48, 0xFF9AD267, 0xFF98CF7D, 0xFF9ED49C, 0xFF9BD1B2, 0xFFA1D6D1, 0xFF9FD3E7, 0xFFB1D035, 0xFFB7D553, 0xFFB4D26A, 0xFFBAD788, 0xFFB8D49E, 0xFFBED9BD, 0xFFBCD6D3, 0xFFC1DBF2, 0xFFD3D840, 0xFFD1D556, 0xFFD7DA74, 0xFFD5D78B, 0xFFDADCA9, 0xFFD8D9C0, 0xFFDEDEDE, 0xFFDCDBF4, 0xFFEED842, 0xFFEBD558, 0xFFF1DA77, 0xFFEFD78D, 0xFFF5DCAC, 0xFFF2D9C2, 0xFFF8DEE1, 0xFFF6DBF7, 0xFF25E31F, 0xFF2BE83E, 0xFF29E554, 0xFF2FEA73, 0xFF2DE789, 0xFF33ECA7, 0xFF30E9BE, 0xFF36EEDC, 0xFF48EB2A, 0xFF46E840, 0xFF4CED5F, 0xFF49EA75, 0xFF4FEF94, 0xFF4DECAA, 0xFF53F1C9, 0xFF51EEDF, 0xFF62EC2D, 0xFF60E843, 0xFF66ED61, 0xFF64EA78, 0xFF6AEF96, 0xFF67ECAD, 0xFF6DF1CB, 0xFF6BEEE1, 0xFF7DEC2F, 0xFF83F14E, 0xFF80EE64, 0xFF86F383, 0xFF84EF99, 0xFF8AF4B7, 0xFF88F1CE, 0xFF8DF6EC, 0xFF9FF43A, 0xFF9DF150, 0xFFA3F66F, 0xFFA1F385, 0xFFA6F8A4, 0xFFA4F5BA, 0xFFAAFAD9, 0xFFA8F6EF, 0xFFBAF43D, 0xFFB7F153, 0xFFBDF672, 0xFFBBF388, 0xFFC1F8A6, 0xFFBFF5BD, 0xFFC4FADB, 0xFFC2F7F2, 0xFFD4F43F, 0xFFDAF95E, 0xFFD7F674, 0xFFDDFB93, 0xFFDBF8A9, 0xFFE1FDC8, 0xFFDFFADE, 0xFFE5FFFC, 0xFFF6FC4A, 0xFFF4F960, 0xFFFAFE7F, 0xFFF8FB95, 0xFFFEFFB4, 0xFFFBFDCA, 0xFFFFFFE9, 0xFFFFFFFF
    };
};

struct snes {
    static constexpr uint32_t kSnesOverscanTop = 7;
    static constexpr uint32_t kSnesOverscanBottom = 8;
};

class iOSMessageManager final : public IMessageManager {
public:
    void DisplayMessage(string title, string message) override {
        printf("[%s]: %s\n", title.c_str(), message.c_str());
    }
};

namespace mesence {

class iOSCore {
public:
    iOSCore();
    ~iOSCore() = default;
    
public:
    virtual void create_paths(void);
    virtual void create_system(void);
    
    virtual void destroy_system(void);
    
    virtual void insert_disc(void);
    
    std::atomic<bool> paused, running;
    virtual bool is_paused(bool = false, bool = false);
    virtual bool is_running(bool = false, bool = false);
    
    virtual void start(void), stop(void);

    virtual int framebuffer_height(void), framebuffer_width(void);

    using AudioVideoBufferCallback = void(*)(void*, uint32_t*, size_t);
    AudioVideoBufferCallback audio_callback;
    virtual void audio_buffer_callback(AudioVideoBufferCallback);

    AudioVideoBufferCallback video_callback;
    virtual void video_buffer_callback(AudioVideoBufferCallback);

    virtual void press_button(uint32_t), release_button(uint32_t);
    
    void* context;
    virtual void set_context(void* context);
};

};

class iOSRenderer : public IRenderingDevice {
public:
    explicit iOSRenderer(std::unique_ptr<Emulator>&, uint32_t, uint32_t);
    ~iOSRenderer() override;
    
    void UpdateFrame(RenderedFrame&) override;
    void ClearFrame() override;
    void Render(RenderSurfaceInfo&, RenderSurfaceInfo&) override;
    void Reset() override {}
    
    void SetFullscreenMode(FullscreenSettings) override {};
    
    bool GetFrameIfReady(std::vector<uint32_t>&, uint32_t&, uint32_t&);
private:
    std::unique_ptr<Emulator>& emulator;
    
    std::atomic<bool> dirty;
    std::pair<std::atomic<uint32_t>, std::atomic<uint32_t>> dimensions;
    std::mutex mutex;
    std::pair<std::vector<uint32_t>, std::vector<uint32_t>> buffers;
};

class iOSSink : public BaseSoundManager {
public:
    explicit iOSSink(std::unique_ptr<Emulator>&, uint32_t = -1);
    ~iOSSink();
    
    void Pause() override;
    void Play(int16_t*, uint32_t, uint32_t, bool);
    void PlayBuffer(int16_t* out_b, uint32_t sample_count, uint32_t sample_rate, bool stereo) override {
        Play(out_b, sample_count, sample_rate, stereo);
    };
    void Stop() override;
    
    void ProcessEndOfFrame() override;
private:
    bool Initialize(uint32_t, bool);
    void Release();

    static void Callback(void*, SDL_AudioStream*, int, int);

    void ReadFromBuffer(uint8_t*, uint32_t);
    void WriteToBuffer(uint8_t*, uint32_t);
    
    std::string GetAvailableDevices() override { return {}; };
    void SetAudioDevice(std::string) override {};

private:
    std::unique_ptr<Emulator>& emulator;
    
    SDL_AudioStream* stream;
    
    uint32_t audio_latency;
    
    std::pair<uint32_t, uint32_t> positions;
    std::vector<uint8_t> buffer;
};

// MARK: CV Input
class CVInput : public IInputProvider {
public:
    std::atomic<uint32_t> keys{0};
    
    bool SetInput(BaseControlDevice* device) override {
        if(device->GetPort() != 0)
            return false;
        
        uint32_t loaded_keys{keys.load()};
        device->SetBitValue(ColecoVisionController::Buttons::Up, loaded_keys & 0x001);
        device->SetBitValue(ColecoVisionController::Buttons::Down, loaded_keys & 0x002);
        device->SetBitValue(ColecoVisionController::Buttons::Left, loaded_keys & 0x004);
        device->SetBitValue(ColecoVisionController::Buttons::Right, loaded_keys & 0x008);
        device->SetBitValue(ColecoVisionController::Buttons::L, loaded_keys & 0x010);
        device->SetBitValue(ColecoVisionController::Buttons::R, loaded_keys & 0x020);
        device->SetBitValue(ColecoVisionController::Buttons::Num1, loaded_keys & 0x040);
        device->SetBitValue(ColecoVisionController::Buttons::Num2, loaded_keys & 0x080);
        device->SetBitValue(ColecoVisionController::Buttons::Num3, loaded_keys & 0x100);
        device->SetBitValue(ColecoVisionController::Buttons::Num4, loaded_keys & 0x200);
        device->SetBitValue(ColecoVisionController::Buttons::Num5, loaded_keys & 0x400);
        device->SetBitValue(ColecoVisionController::Buttons::Num6, loaded_keys & 0x800);
        device->SetBitValue(ColecoVisionController::Buttons::Num7, loaded_keys & 0x1000);
        device->SetBitValue(ColecoVisionController::Buttons::Num8, loaded_keys & 0x2000);
        device->SetBitValue(ColecoVisionController::Buttons::Num9, loaded_keys & 0x4000);
        device->SetBitValue(ColecoVisionController::Buttons::Num0, loaded_keys & 0x8000);
        device->SetBitValue(ColecoVisionController::Buttons::Star, loaded_keys & 0x10000);
        device->SetBitValue(ColecoVisionController::Buttons::Pound, loaded_keys & 0x20000);
        return true;
    }
};

// MARK: GB Input
class GBInput : public IInputProvider {
public:
    std::atomic<uint32_t> keys{0};
    
    bool SetInput(BaseControlDevice* device) override {
        if(device->GetPort() != 0)
            return false;

        uint32_t loaded_keys{keys.load()};
        device->SetBitValue(GbController::Buttons::A, loaded_keys & 0x001);
        device->SetBitValue(GbController::Buttons::B, loaded_keys & 0x002);
        device->SetBitValue(GbController::Buttons::Select, loaded_keys & 0x004);
        device->SetBitValue(GbController::Buttons::Start, loaded_keys & 0x008);
        device->SetBitValue(GbController::Buttons::Right, loaded_keys & 0x010);
        device->SetBitValue(GbController::Buttons::Left, loaded_keys & 0x020);
        device->SetBitValue(GbController::Buttons::Up, loaded_keys & 0x040);
        device->SetBitValue(GbController::Buttons::Down, loaded_keys & 0x080);
        return true;
    }
};

// MARK: GBA Input
class GBAInput : public IInputProvider {
public:
    std::atomic<uint32_t> keys{0};
    
    bool SetInput(BaseControlDevice* device) override {
        if(device->GetPort() != 0)
            return false;

        uint32_t loaded_keys{keys.load()};
        device->SetBitValue(GbaController::Buttons::A, loaded_keys & 0x001);
        device->SetBitValue(GbaController::Buttons::B, loaded_keys & 0x002);
        device->SetBitValue(GbaController::Buttons::Select, loaded_keys & 0x004);
        device->SetBitValue(GbaController::Buttons::Start, loaded_keys & 0x008);
        device->SetBitValue(GbaController::Buttons::Right, loaded_keys & 0x010);
        device->SetBitValue(GbaController::Buttons::Left, loaded_keys & 0x020);
        device->SetBitValue(GbaController::Buttons::Up, loaded_keys & 0x040);
        device->SetBitValue(GbaController::Buttons::Down, loaded_keys & 0x080);
        device->SetBitValue(GbaController::Buttons::R, loaded_keys & 0x100);
        device->SetBitValue(GbaController::Buttons::L, loaded_keys & 0x200);
        return true;
    }
};

// MARK: PCE Input
class PCEInput : public IInputProvider {
public:
    std::atomic<uint32_t> keys{0};
    
    bool SetInput(BaseControlDevice* device) override {
        if(device->GetPort() != 0)
            return false;
        
        uint32_t loaded_keys{keys.load()};
        device->SetBitValue(PceController::Buttons::Up, loaded_keys & 0x001);
        device->SetBitValue(PceController::Buttons::Down, loaded_keys & 0x002);
        device->SetBitValue(PceController::Buttons::Left, loaded_keys & 0x004);
        device->SetBitValue(PceController::Buttons::Right, loaded_keys & 0x008);
        device->SetBitValue(PceController::Buttons::Select, loaded_keys & 0x010);
        device->SetBitValue(PceController::Buttons::Run, loaded_keys & 0x020);
        device->SetBitValue(PceController::Buttons::I, loaded_keys & 0x040);
        device->SetBitValue(PceController::Buttons::II, loaded_keys & 0x080);
        return true;
    }
};

// MARK: NES Input
class NESInput : public IInputProvider {
public:
    std::atomic<uint32_t> keys{0};
    
    bool SetInput(BaseControlDevice* device) override {
        if(device->GetPort() != 0)
            return false;

        uint32_t loaded_keys{keys.load()};
        device->SetBitValue(NesController::Buttons::A, loaded_keys & 0x001);
        device->SetBitValue(NesController::Buttons::B, loaded_keys & 0x002);
        device->SetBitValue(NesController::Buttons::Select, loaded_keys & 0x004);
        device->SetBitValue(NesController::Buttons::Start, loaded_keys & 0x008);
        device->SetBitValue(NesController::Buttons::Right, loaded_keys & 0x010);
        device->SetBitValue(NesController::Buttons::Left, loaded_keys & 0x020);
        device->SetBitValue(NesController::Buttons::Up, loaded_keys & 0x040);
        device->SetBitValue(NesController::Buttons::Down, loaded_keys & 0x080);
        return true;
    }
};

// MARK: SNES Input
class SNESInput : public IInputProvider {
public:
    std::atomic<uint32_t> keys{0};
    
    bool SetInput(BaseControlDevice* device) override {
        if(device->GetPort() != 0)
            return false;

        uint32_t loaded_keys{keys.load()};
        device->SetBitValue(SnesController::Buttons::A, loaded_keys & 0x001);
        device->SetBitValue(SnesController::Buttons::B, loaded_keys & 0x002);
        device->SetBitValue(SnesController::Buttons::Select, loaded_keys & 0x004);
        device->SetBitValue(SnesController::Buttons::Start, loaded_keys & 0x008);
        device->SetBitValue(SnesController::Buttons::Right, loaded_keys & 0x010);
        device->SetBitValue(SnesController::Buttons::Left, loaded_keys & 0x020);
        device->SetBitValue(SnesController::Buttons::Up, loaded_keys & 0x040);
        device->SetBitValue(SnesController::Buttons::Down, loaded_keys & 0x080);
        device->SetBitValue(SnesController::Buttons::R, loaded_keys & 0x100);
        device->SetBitValue(SnesController::Buttons::L, loaded_keys & 0x200);
        device->SetBitValue(SnesController::Buttons::X, loaded_keys & 0x400);
        device->SetBitValue(SnesController::Buttons::Y, loaded_keys & 0x800);
        return true;
    }
};

// MARK: WS Input
class WSInput : public IInputProvider {
public:
    std::atomic<uint32_t> keys{0};
    
    bool SetInput(BaseControlDevice* device) override {
        if(device->GetPort() != 0)
            return false;

        uint32_t loaded_keys{keys.load()};
        device->SetBitValue(WsController::Buttons::Up, loaded_keys & 0x001);
        device->SetBitValue(WsController::Buttons::Down, loaded_keys & 0x002);
        device->SetBitValue(WsController::Buttons::Left, loaded_keys & 0x004);
        device->SetBitValue(WsController::Buttons::Right, loaded_keys & 0x008);
        
        device->SetBitValue(WsController::Buttons::Up2, loaded_keys & 0x010);
        device->SetBitValue(WsController::Buttons::Down2, loaded_keys & 0x020);
        device->SetBitValue(WsController::Buttons::Left2, loaded_keys & 0x040);
        device->SetBitValue(WsController::Buttons::Right2, loaded_keys & 0x080);
        
        device->SetBitValue(WsController::Buttons::Sound, loaded_keys & 0x100);
        device->SetBitValue(WsController::Buttons::Start, loaded_keys & 0x200);
        
        device->SetBitValue(WsController::Buttons::B, loaded_keys & 0x400);
        device->SetBitValue(WsController::Buttons::A, loaded_keys & 0x800);
        return true;
    }
};
