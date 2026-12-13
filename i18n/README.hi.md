# Apple Silicon Mac पर Age of Mythology: Retold चलाएँ (CrossOver के बिना)

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [العربية](README.ar.md) · **हिन्दी**

मुफ़्त टूल्स से M-सीरीज़ चिप वाले Mac पर **Age of Mythology: Retold** (Steam ऐप 1934680, केवल DirectX 12) चलाने
का तरीका: [Sikarugir](https://github.com/Sikarugir-App/Sikarugir) रैपर, Sikarugir के साथ आने वाला D3DMetal, और
**CrossOver 26.3 के सार्वजनिक सोर्स कोड से बनाया गया Wine** (LGPL)।
परीक्षण: MacBook Pro M1 Pro, 16 GB, macOS 26.6।

## समस्या

Sikarugir के इंजनों (Wine 11, Wine 10, CX24) के साथ गेम खुलते ही बंद हो जाता है। गेम की एंटी-टैम्पर सुरक्षा
जानबूझकर हज़ारों अवैध निर्देश चलाती है और उन्हें अपने exception handler से संभालती है। ये Wine संस्करण उन्हें
सही ढंग से नहीं भेजते और गेम `Unhandled illegal instruction at 0x143720FBC` के साथ क्रैश हो जाता है।
CrossOver 26 इसे संभाल लेता है, और उसका सोर्स कोड सार्वजनिक है।

## आवश्यकताएँ

- Rosetta 2 के साथ Apple Silicon Mac
- Sikarugir और एक रैपर जिसमें Steam और गेम इंस्टॉल हों (इंजन 10 या 11, D3DMetal चालू), पाथ में स्पेस नहीं
- बिल्ड करने के लिए: Xcode/Command Line Tools, Homebrew और लगभग 10 GB खाली जगह

## त्वरित इंस्टॉलेशन

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## सोर्स से बिल्ड करें

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

Steam में पहला लॉगिन आपको खुद करना होगा। पहली बार चलाने में कुछ मिनट लगते हैं।

## ज्ञात समस्याएँ

- इस Wine के साथ Steam का इंटरफ़ेस काला दिखता है, इसलिए Steam छिपकर (`-silent`) शुरू होता है और सीधे गेम खोलता है।
- अगर ऐप को हटाएँ या नाम बदलें: `CX_APPLEGPTK_LIBD3DSHARED_PATH` अपडेट करें और `$TMPDIR/winetemp-*` हटाएँ।

## क्या शामिल नहीं है

D3DMetal (Apple का स्वामित्व, Sikarugir के साथ आता है), गेम और Steam। Wine/CrossOver कोड LGPL के तहत है।

पूरी तकनीकी जानकारी: [English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
