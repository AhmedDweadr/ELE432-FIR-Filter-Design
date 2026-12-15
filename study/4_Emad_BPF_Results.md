<div dir="rtl">

# 4. الـ BPF ومقارنة النتايج

**Emad**

**جزئك:** الـ **Band Pass Filter** وإجابة السؤالين عليه، وبعدها مقارنة الـ 3 فلاتر، وتأثير الـ order، وتختار أنهي window إمتى.

## إزاي تقرا الرسمة

- **Passband:** عند 0 dB، يعني الإشارة بتعدّي زي ما هي.
- **Cutoff:** كل المنحنيات بتتقابل عند −6 dB.
- **Transition band:** المنطقة اللي المنحنى بينزل فيها.
- **Stopband:** المنطقة المرفوضة، والـ lobes اللي فيها هي التسريب.

## الفلتر بتاعك: BPF

المواصفات: Fs = 1200 Hz، و Cutoff من 200 لـ 400 Hz، و Order = 200. بيعدّي اللي بين 200 و 400 Hz ويمنع الباقي.

**إجابة السؤال التاني (الحسابات):**

| Window | Peak side lobe للـ window (dB) | Main lobe (×π) | Main lobe (Hz) | أعلى side lobe للفلتر (dB) |
|---|---|---|---|---|
| Rectangular | −13.26 | 0.0199 | 11.94 | −21.2 |
| Bartlett | −26.52 | 0.0400 | 23.99 | −26.5 |
| Hamming | −42.65 | 0.0402 | 24.13 | −53.4 |
| Hann | −31.47 | 0.0400 | 23.99 | −43.9 |
| Blackman | −58.11 | 0.0600 | 36.00 | −75.3 |
| Kaiser (β = 5) | −36.87 | 0.0377 | 22.60 | −54.2 |

**إجابة السؤال الأول (الفرق بين الـ windows):**

![BPF](../figures/BPF_all.png)

- فيه transition من الناحيتين، عند 200 وعند 400 Hz.
- Rectangular أحدّ حواف، بس التسريب جنب الـ band واصل −21 dB.
- Bartlett عزله حوالي −26 dB، وقريب من Rectangular بعيد عن الـ band.
- Hamming و Kaiser حوالي −53 و −54 dB.
- Hann بيبدأ عند −44 dB، وبعدها بينزل بسرعة كل ما تبعد.
- Blackman أحسن عزل (−75 dB)، والـ main lobe بتاعها أعرض واحد: 36 Hz.

صور بلوك Digital Filter Design للفلتر ده: [Rectangular](../screenshots/BPF_Rectangular.png) · [Bartlett](../screenshots/BPF_Bartlett.png) · [Hamming](../screenshots/BPF_Hamming.png) · [Hann](../screenshots/BPF_Hann.png) · [Blackman](../screenshots/BPF_Blackman.png) · [Kaiser](../screenshots/BPF_Kaiser.png)

## مقارنة الـ 3 فلاتر: أعلى side lobe في الـ stopband

كل ما الرقم سالب أكتر، العزل أحسن. القياس بعد أول null بعد الـ cutoff:

| Window | LPF (dB) | HPF (dB) | BPF (dB) |
|---|---|---|---|
| Rectangular | −20.4 | −21.4 | −21.2 |
| Bartlett | −26.2 | −25.9 | −26.5 |
| Hann | −43.9 | −43.9 | −43.9 |
| Hamming | −54.8 | −52.1 | −53.4 |
| Kaiser (β = 5) | −55.1 | −53.6 | −54.2 |
| Blackman | −75.3 | −75.3 | −75.3 |

الترتيب واحد في الـ 3 فلاتر، لأن العزل بييجي من شكل الـ window مش من نوع الفلتر.

## خرج الـ Simulink (PSD)

الدخل white noise، فشكل الـ PSD بتاع الخرج بيبين شكل الفلتر:

![LPF PSD](../figures/LPF_simulink_psd.png)
![BPF PSD](../figures/BPF_simulink_psd.png)

- Rectangular و Bartlett باين فيهم التسريب في الـ stopband.
- باقي الـ windows بتنزل لأرضية واحدة تقريباً. الأرضية دي حد القياس بتاع `pwelch` نفسه مش الفلتر، فمينفعش نقارن Blackman و Hamming من الرسمة دي. المقارنة بينهم من رسومات الـ magnitude response.
- الـ BPF شكله متعرّج أكتر لأن عدد الـ samples أقل: 2 ثانية × 1200 = 2400 sample بس.

## تأثير الـ order

من 50 لـ 200، مع Hamming:

| | Order 50 | Order 200 |
|---|---|---|
| Main-lobe width | 0.164π | 0.040π |
| Peak side lobe للـ window | −42.3 dB | −42.7 dB |

العرض قل حوالي 4 مرات، والـ side lobe تقريباً ثابت. يعني **الـ order بيتحكم في الـ transition، والـ window بتتحكم في الـ attenuation**. وتمن الـ order العالي: حسابات أكتر وتأخير أطول.

## تختار أنهي window

| المطلوب | الاختيار |
|---|---|
| أضيق transition، والعزل مش مهم | Rectangular |
| توازن كويس للاستخدام العام | Hamming |
| عايز تحدد الـ attenuation بنفسك | Kaiser (بتغيّر β) |
| أعلى عزل | Blackman |

## تقول إيه في المناقشة (حوالي دقيقتين)

> الـ BPF بيعدّي من 200 لـ 400 Hz بـ order 200. في الـ 3 فلاتر ترتيب الـ windows طلع واحد. الـ Rectangular أسرع نزول بس العزل حوالي 20 dB بس. الـ Blackman أحسن عزل، 75 dB، بس الـ transition أعرض. Hamming و Kaiser بيدّوا حوالي 52 لـ 55 dB مع transition معقول، وعشان كده هما الأنسب للاستخدام العام. الـ order في الـ BPF أكبر 4 مرات، فالـ main lobe بقى أضيق حوالي 4 مرات، بس الـ side lobes بالـ dB متغيرتش تقريباً. ده بيأكد إن الـ order بيتحكم في الـ transition، والـ window بتتحكم في الـ attenuation. وفي الـ Simulink دخّلنا white noise، والخرج أكد إن كل فلتر بيعدّي الترددات المطلوبة منه.

## أسئلة متوقعة

**1. الـ attenuation بالـ 75 dB معناه إيه؟**
الـ amplitude بيقل حوالي 5600 مرة: 10^(75/20). أما 20 dB فمعناها 10 مرات بس.

**2. ليه نتايج الـ LPF والـ HPF شبه بعض؟**
نفس الـ order والـ cutoff والـ windows. والـ HPF المثالي هو all-pass ناقص LPF.

**3. إزاي تحسّن الـ transition من غير ما تخسر العزل؟**
أزوّد الـ order وأسيب نفس الـ window.

**4. ليه مش بنستخدم Blackman دايماً؟**
الـ main lobe بتاعها أعرض 1.5 مرة من Hamming، فمحتاجة order أعلى عشان توصل لنفس الـ transition، يعني حسابات وتأخير أكتر.

**5. ليه الـ passband في الـ PSD مش عند 0 dB؟**
لأن ده power لكل Hz مش gain. الـ noise الـ variance بتاعه 1 وموزّع على Fs/2، فالمستوى = 10·log10(2/48000) ≈ −44 dB/Hz، وده اللي باين في رسمة الـ LPF.

[رجوع للتقسيم](README.md)

</div>
