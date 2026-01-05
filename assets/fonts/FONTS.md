# Font Files Required

Please download the following font files and place them in this directory:

## Poppins (from Google Fonts)
Download: https://fonts.google.com/specimen/Poppins

Required files:
- Poppins-Light.ttf
- Poppins-Regular.ttf
- Poppins-Medium.ttf
- Poppins-SemiBold.ttf
- Poppins-Bold.ttf

## Space Grotesk (from Google Fonts)
Download: https://fonts.google.com/specimen/Space+Grotesk

Required files:
- SpaceGrotesk-Regular.ttf
- SpaceGrotesk-Medium.ttf
- SpaceGrotesk-Bold.ttf

## Quick Download Instructions

1. Visit the Google Fonts links above
2. Click "Download family" button
3. Extract the ZIP file
4. Copy the required .ttf files to this folder
5. Run `flutter pub get` to refresh assets

## Alternative: Command Line

```bash
# macOS/Linux
cd assets/fonts

# Poppins
curl -L "https://fonts.google.com/download?family=Poppins" -o poppins.zip && \
unzip poppins.zip && \
mv static/Poppins-{Light,Regular,Medium,SemiBold,Bold}.ttf . && \
rm -rf static poppins.zip OFL.txt

# Space Grotesk
curl -L "https://fonts.google.com/download?family=Space+Grotesk" -o space.zip && \
unzip space.zip && \
mv SpaceGrotesk-{Regular,Medium,Bold}.ttf . 2>/dev/null || mv static/SpaceGrotesk-{Regular,Medium,Bold}.ttf . && \
rm -rf static space.zip OFL.txt README.txt
```
