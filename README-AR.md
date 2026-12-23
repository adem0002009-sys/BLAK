# BLAK — Patch Control Center (iOS)

مشروع Xcode كامل (SwiftUI) لتطبيق **BLAK**. كيتبنى سحابياً على GitHub Actions وكيطلع ليك **IPA غير موقّع**، من بعد تسينيه بـ ESign.

---

## 1) شنو كاين فالمشروع

```
BLAK-ios-project/
├── project.yml                  ← تعريف المشروع (XcodeGen)
├── .github/workflows/build-ipa.yml  ← البناء السحابي (IPA)
├── BLAK/
│   ├── App/BLAKApp.swift        ← نقطة الدخول
│   ├── UI/
│   │   ├── BLAKRootView.swift   ← الشاشة الرئيسية (نفس تصميم الصور)
│   │   ├── BLAKPatchCard.swift  ← كارطة الباتش
│   │   ├── BLAKSettingsSheet.swift
│   │   ├── Theme.swift          ← الألوان
│   │   └── Toast.swift
│   ├── Core/
│   │   ├── Patch.swift          ← لائحة الباتشات (بدّلها من هنا)
│   │   ├── Store.swift          ← الحالة + الحفظ + جسر المحرّك
│   │   ├── Device.swift         ← كشف الجهاز/iOS الحقيقي
│   │   ├── GameLauncher.swift    ← تحليل اللعبة (freefire://)
│   │   └── PatchBridge.swift    ← ملف patches.json + blak://
│   └── Resources/
│       ├── Info.plist
│       └── Assets.xcassets/      ← AppIcon (1024 + كل القياسات) + blak-wall
└── README-AR.md
```

**شنو كيدير التطبيق فعلياً:**
- كيقرا نسخة iOS والجهاز الحقيقيين ويعرضهم فـ DEVICE STATUS.
- الباتشات كتفعّل/تطفى وكتتحفظ (UserDefaults) — كترجع كيف كانت من بعد ما تسد التطبيق.
- كيكتب `patches.json` فـ Documents فيه الباتشات المفعّلة (باش يقراه المحرّك).
- كيحلّ Free Fire (freefire:// / freefireth:// / freefiremax://) وإلا فتح ليك App Store.
- كيقبل deep link: `blak://apply?p=<base64>` باش تحمّل بروفايل جاهز.

**نقطة تقنية مهمة:** تطبيق iOS بوحدو ما كيقدرش يكتب فذاكرة تطبيق آخر (sandbox). اللي كيطبّق الباتش فعلاً هو المحرّك (مشروع 3105 / dylib محقون). هاد التطبيق هو **لوحة التحكم** اللي كتعطي المحرّك الاختيار عبر `patches.json`. الربط كيدار فـ `Store.swift` فـ `BLAKPatchApplier.applying`.

---

## 2) كيفاش تطلع IPA (GitHub Actions)

1. دير ريبو جديد فـ GitHub (Private ولا Public، ماشي مشكل).
2. حمّل الملفات كاملة بحال ما هي (بما فيها مجلد `.github` — إلا خبّاه Explorer، رفعو من GitHub "Add file → Upload files").
3. سير لـ **Actions** → «Build BLAK IPA» → **Run workflow**.
4. تسنّى ~3-6 دقايق. من بعد دخل لـ **Artifacts** → حمّل `BLAK-unsigned-ipa.zip`.
5. حلّ الـ zip → تلقى `BLAK.ipa` (غير موقّع).

### الطريقة بالكود (إلا بغيتي terminal)

```bash
git init
git add .
git commit -m "BLAK ios"
git branch -M main
git remote add origin https://github.com/<USER>/<REPO>.git
git push -u origin main
```

البناء كيبدا وحدو مع أول push.

---

## 3) التوقيع والتنصيب

1. صيفط `BLAK.ipa` لـ iPhone (Telegram / iCloud / AirDrop).
2. حلّو بـ **ESign** → **Signature**.
3. ختار نفس الشهادة اللي كتستعمل عادة → **Sign**.
4. من بعد التوقيع: **Install**. إلا كانت نسخة قديمة من BLAK منصّبة، دير **Overwrite** (باش ما يطيرش الـ data) — إلا ما كانتش، تنصيب عادي.

> ⚠️ IPA غير موقّع ما كيتنصّبش بوحدو. خاصو توقيع (ESign / Sideloadly / AltStore).

---

## 4) كيفاش تبدّل حاجة

| بغيتي تبدّل | فين |
|---|---|
| سميّة/لائحة الباتشات | `BLAK/Core/Patch.swift` |
| الألوان | `BLAK/UI/Theme.swift` |
| الخلفية | بدّل `blak-wall.jpg` فـ `Assets.xcassets/blak-wall.imageset/` |
| الأيقونة | بدّل `appicon-1024.png` + عاود ولّد القياسات (ولا خلي XcodeGen/الأصول) |
| رقم النسخة | `project.yml` → `MARKETING_VERSION` و `CURRENT_PROJECT_VERSION` |
| Bundle ID | `project.yml` → `PRODUCT_BUNDLE_IDENTIFIER` |
| السميّة اللي كتبان تحت الأيقونة | `Resources/Info.plist` → `CFBundleDisplayName` |

بعد أي تبديل: commit + push → Actions كيعاود يبني IPA جديدة.

---

## 5) البناء المحلي (إلا عندك Mac)

```bash
brew install xcodegen
xcodegen generate
open BLAK.xcodeproj
```

من بعد: ختار التيم ديالك فـ Signing & Capabilities → شغّل على الجهاز.
