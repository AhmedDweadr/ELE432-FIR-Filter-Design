<div dir="rtl">

# 1. المقدمة والكود والـ Simulink (للـ 3 فلاتر)

**Ahmed**

**جزئك:** تفتح المناقشة وتعرّف المشروع، وبعدها تشرح الكود بيعمل إيه، وإزاي حسبنا الأرقام، وموديل الـ Simulink وبلوك الـ Digital Filter Design.

## الملفات

| الملف | بيعمل إيه |
|---|---|
| [run_all.m](../run_all.m) | بيشغّل الاتنين اللي تحت بالترتيب |
| [fir_project.m](../fir_project.m) | بيصمم الـ 18 فلتر، ويحسب الأرقام، ويحفظ الرسومات |
| [build_simulink_model.m](../build_simulink_model.m) | بيعمل موديل `fir_filters.slx`، ويشغّله، ويرسم الـ PSD |

عشان تشغّل المشروع كله، اكتب `run_all` في الـ Command Window.

## شرح `fir_project.m`

| السطور | الشرح |
|---|---|
| 17–19 | مواصفات الـ 3 فلاتر: النوع، والـ order، و Fs، و Fc |
| 21–23 | أسماء الـ windows، و β = 5، وعدد نقط الـ frequency response (8192) |
| 28 و 37 | loop على الفلاتر، وجواها loop على الـ windows: 3 × 6 = 18 |
| 31 | الـ normalized cutoff: `Fc / (Fs/2)` |
| 38 | بيعمل الـ window بالـ function `makeWindow` |
| 41 | **أهم سطر:** `fir1` بيصمم الفلتر بالـ window method |
| 44–45 | `freqz` بيحسب الـ response، وبعدها تحويل لـ dB |
| 48–49 | الـ peak side lobe والـ main lobe، بالـ rad وبالـ Hz |
| 52 | أعلى side lobe للفلتر في الـ stopband |
| 54–58 | بيضيف صف في جدول النتايج |
| 78–80 | بيحفظ الرسومات PNG |
| 98–99 | بيحفظ `results.csv`، والمعاملات في `fir_coeffs.mat` للـ Simulink |

</div>

```matlab
h = fir1(S.N, Wn, S.type, w);   % order, normalized cutoff, type, window
```

<div dir="rtl">

### إزاي `windowLobes` بتحسب الأرقام (سطور 115–126)

1. بتعمل FFT بـ 2^16 نقطة (zero padding) عشان النقط تبقى قريبة والقياس دقيق.
2. بتقسم على `W(1)`، فقمة الـ main lobe تبقى 1، يعني 0 dB.
3. بتمشي من القمة لتحت لحد أول null.
4. الـ main-lobe width = 2 × تردد أول null، لأن الـ spectrum متماثل.
5. أعلى قيمة بعد الـ null هي الـ peak side lobe.

`filterSidelobe` (سطور 128–140) نفس الفكرة بس على الفلتر: بتبدأ من الـ cutoff، وتعدّي أول null، وتاخد أعلى قيمة. في الـ BPF بتقيس الناحية اللي فوق 400 Hz.

## شرح `build_simulink_model.m`

| السطور | الشرح |
|---|---|
| 11 | بيحمّل المعاملات من `fir_coeffs.mat` |
| 17–20 | لو الموديل موجود بيستخدمه زي ما هو، عشان إعدادات البلوكات متضيعش |
| 31–33 | مصدر white noise لكل فلتر (بلوك Random Number) |
| 38–45 | 6 بلوكات Discrete FIR Filter لكل فلتر، وخرجهم لـ To Workspace |
| 51–56 | بلوك **Digital Filter Design** لكل فلتر |
| 66 | تشغيل الـ simulation |
| 74 | `pwelch` بيحسب الـ PSD لكل خرج |

**ليه white noise؟** طاقته متوزعة بالتساوي على كل الترددات، فشكل الـ spectrum بتاع الخرج بيبقى هو شكل الفلتر نفسه.

![Simulink model](../figures/simulink_model.png)

## بلوك Digital Filter Design

ده البلوك المطلوب بالاسم في المشروع. الإعدادات:

| الإعداد | LPF / HPF | BPF |
|---|---|---|
| Response | Lowpass / Highpass FIR | Bandpass FIR |
| Design method | Window | Window |
| Order mode | Specify | Specify |
| Order | 50 | 200 |
| Input sample rate | 48000 Hz | 1200 Hz |
| Cutoff (6dB) | 10800 Hz | 200 و 400 Hz |
| Window parameter (للـ Kaiser) | 5 | 5 |

لكل فلتر غيّرنا الـ window 6 مرات وخدنا screenshot، فبقوا 18 في [screenshots/](../screenshots):

![LPF Kaiser](../screenshots/LPF_Kaiser.png)

**مهم:** رسومات الـ PSD جاية من بلوكات الـ Discrete FIR Filter. بلوك الـ Digital Filter Design خرجه داخل على Terminator، وبنستخدمه عشان نوري التصميم نفسه.

## تقول إيه في المناقشة (حوالي دقيقتين)

> مشروعنا تصميم FIR filters بالـ window method. عندنا LPF و HPF بـ cutoff 10.8 kHz و order 50، و BPF من 200 لـ 400 Hz بـ order 200. كل فلتر صممناه بـ 6 windows، يعني 18 تصميم، وقارنّا بينهم. هبدأ بإزاي نفّذناهم. لكل واحد بنعمل الـ window، وندّيها لـ `fir1` مع الـ order والـ cutoff متقسم على نص Fs. بعدها بنرسم الـ response بـ `freqz`. عشان نقيس الـ window بناخد FFT بـ 65536 نقطة، وندوّر على أول null، وضعفه هو الـ main-lobe width، وأعلى قيمة بعده هي الـ peak side lobe. المعاملات بتتحفظ وتدخل موديل الـ Simulink، وهناك بندخّل white noise على كل فلتر ونرسم الـ PSD بتاع الخرج. وعملنا كمان نفس التصميمات ببلوك Digital Filter Design، والرسومات طلعت متطابقة. وسارة هتشرح النظرية اللي ورا الكلام ده والـ LPF.

## أسئلة متوقعة

**1. `fir1` بتعمل إيه بالظبط؟**
بتحسب الـ impulse response المثالي للـ cutoff، وتضربه في الـ window، وبعدين تظبط الـ gain عشان يبقى 1 في الـ passband.

**2. ليه بتقسم على Fs/2؟**
لأن MATLAB بيعتبر 1 هي نص الـ sampling frequency (Nyquist). 10800 / 24000 = 0.45.

**3. ليه FFT بـ 2^16 والـ window طولها 51 بس؟**
الـ zero padding مش بيضيف معلومات، بس بيدي نقط أكتر على نفس المنحنى، فنلاقي مكان الـ null والقمة بدقة.

**4. ليه `S.N + 1` في طول الـ window؟**
لأن order 50 معناه 51 معامل، والـ window لازم تبقى نفس الطول.

**5. لو عايز تغيّر الـ cutoff تعمل إيه؟**
أغيّر `Fc` في سطور 17–19 من `fir_project.m`، وأمسح `fir_filters.slx` عشان الموديل يتبني بالمعاملات الجديدة، وأشغّل `run_all`. بعدها لازم أظبط بلوكات Digital Filter Design بإيدي من جديد.

[رجوع للتقسيم](README.md) · [اللي بعده: النظرية والـ LPF](2_Sara_LPF_Theory.md)

</div>
