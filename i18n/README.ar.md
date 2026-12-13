# تشغيل Age of Mythology: Retold على أجهزة Mac بمعالجات Apple Silicon (بدون CrossOver)

🌐 [Español](../README.md) · [English](../README.en.md) · [Português](README.pt.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Русский](README.ru.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **العربية** · [हिन्दी](README.hi.md)

طريقة تشغيل **Age of Mythology: Retold** (‏Steam، التطبيق 1934680، يدعم DirectX 12 فقط) على جهاز Mac بشريحة M
باستخدام أدوات مجانية: غلاف [Sikarugir](https://github.com/Sikarugir-App/Sikarugir)، ومكتبة D3DMetal المرفقة مع
Sikarugir، و**Wine مبني من الشيفرة المصدرية العامة لـ CrossOver 26.3** (رخصة LGPL).
تمت التجربة على MacBook Pro M1 Pro بذاكرة 16 جيجابايت ونظام macOS 26.6.

## المشكلة

مع محركات Sikarugir ‏(Wine 11 وWine 10 وCX24) تفتح اللعبة ثم تُغلق فوراً. نظام الحماية في اللعبة يولّد عمداً آلاف
التعليمات غير الصالحة ويعالجها بمعالج استثناءات خاص به، وهذه الإصدارات من Wine لا تمررها بشكل صحيح فتتعطل اللعبة
برسالة `Unhandled illegal instruction at 0x143720FBC`. أما CrossOver 26 فيتعامل معها، وشيفرته المصدرية متاحة للعامة.

## المتطلبات

- جهاز Mac بمعالج Apple Silicon مع Rosetta 2
- ‏Sikarugir مع غلاف مثبت فيه Steam واللعبة (المحرك 10 أو 11، مع تفعيل D3DMetal)، ومسار بدون مسافات
- للبناء: Xcode أو Command Line Tools، وHomebrew، ونحو 10 جيجابايت مساحة فارغة

## التثبيت السريع

```zsh
git clone https://github.com/RubenCamargo23/aom-retold-mac && cd aom-retold-mac/scripts
./00-descargar-precompilado.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

## البناء من المصدر

```zsh
./01-dependencias.sh && ./02-fuentes.sh && ./03-configurar.sh && ./04-compilar.sh
./05-instalar-en-wrapper.sh /Applications/AoMRetold.app
./06-verificar.sh --lanzar
```

يجب أن تُدخل بيانات تسجيل الدخول الأول إلى Steam بنفسك. التشغيل الأول يستغرق بضع دقائق.

## مشكلات معروفة

- واجهة Steam تظهر سوداء مع هذا الإصدار من Wine، لذلك يبدأ Steam مخفياً (`-silent`) ويفتح اللعبة مباشرة.
- إذا نقلت التطبيق أو غيّرت اسمه: حدّث `CX_APPLEGPTK_LIBD3DSHARED_PATH` واحذف `$TMPDIR/winetemp-*`.

## ما لا يتضمنه المستودع

‏D3DMetal (ملكية Apple، يأتي مع Sikarugir)، واللعبة، وSteam. شيفرة Wine/CrossOver مرخصة بـ LGPL.

التفاصيل التقنية الكاملة: [English](../README.en.md) · [AGENTS.md](../AGENTS.md) · [specs/](../specs/)
