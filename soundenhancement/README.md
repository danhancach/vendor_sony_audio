# Sound Enhancement (stock A15 UI)

Stock `com.sonyericsson.soundenhancement` priv-app for Sony audio mode UI:

- Settings → Sound → Sound quality (via `MANUFACTURER_APPLICATION_SETTING`)
- Dolby / DSEE-HX / equalizer / spatial toggles (`AudioManager.setParameters`)
- Effect priority app list: requires stock `ExtendedAudioService` (`content://extaudio/info`)

## Blobs / Source SSOT

UI hoạt động hiện tại là bản nguồn mở Material 3 Expressive trong
`hardware/sony/XperiaModules/Audio/SoundEnhancement` (xem `Android.bp` tại thư mục này; prebuilt APK trong `proprietary/` đã được tắt).

File APK trong `proprietary/` chỉ được giữ làm tham chiếu lịch sử khi đối chiếu với stock firmware `67.2.A.3.178` (`.stock-fw/extracted`):

```bash
./extract-from-stock.sh
```

## Depends on

- `vendor/sony/audio/dolby` — daxService, Dolby HAL, `libswdap`
- Framework mode routing / effect priority: hub `device/sony/pdx237/patchs/`
- Device whitelist `audio_app_white_list.xml` (33-app cap): đã apply trên `device/sony/sm8550-common` — không còn patch trong repo audio

ROM patches sau sync:

```bash
device/sony/pdx237/patchs/apply.sh
```

Settings hosts manufacturer tiles under `sound_quality_category` in
`packages/apps/Settings/res/xml/sound_settings.xml`.
