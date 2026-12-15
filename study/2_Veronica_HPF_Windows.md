<div dir="rtl">

# 2. الـ HPF والفرق بين الـ windows

**Veronica**

**جزئك:** الفرق بين الـ 6 windows، وبعدها الـ **High Pass Filter** وإجابة السؤالين عليه.

## المصطلحين الأساسيين

- **Main-lobe width:** عرض القمة الرئيسية في الـ spectrum بتاع الـ window، من أول null على الشمال لأول null على اليمين (null-to-null).
- **Peak side-lobe level:** ارتفاع أعلى side lobe بالنسبة للـ main lobe بالـ dB. كل ما الرقم سالب أكتر يبقى أحسن.

![windows](../figures/windows.png)

## القوانين التقريبية (N = عدد الـ taps)

| Window | Main-lobe width |
|---|---|
| Rectangular | 4π/N |
| Bartlett و Hann و Hamming | 8π/N |
| Blackman | 12π/N |

مثال: Rectangular بطول 51 يبقى 4π/51 = 0.0784π، وإحنا قسنا 0.078π.

## الفرق بين كل window والتانية

- **Rectangular:** قطع مباشر. أضيق main lobe وأعلى side lobes. أسرع نزول، بس أسوأ عزل.
- **Bartlett:** مثلث. الـ side lobes أحسن من Rectangular، بس الـ main lobe ضعف العرض.
- **Hann:** cosine بينزل لصفر عند الأطراف. الـ side lobes البعيدة بتنزل بسرعة.
- **Hamming:** زي Hann بس أطرافها 0.08 بدل صفر. القيمة دي بتنزّل أول side lobe، فأعلى side lobe أقل من Hann، بس البعيدة بتنزل أبطأ.
- **Blackman:** فيها cosine term زيادة. أقل side lobes وأوسع main lobe.
- **Kaiser:** فيها parameter اسمه β بيتحكم في الـ trade-off. β = 0 يبقى Rectangular، وكل ما β تزيد الـ side lobes تنزل والـ main lobe يوسع.

## Kaiser و β = 5

القانون بين β والـ attenuation المطلوب A (لما A أكبر من 50 dB):

</div>

```
beta = 0.1102 * (A - 8.7)
```

<div dir="rtl">

لو β = 5 يبقى A ≈ 54 dB. والفلاتر بتاعتنا بالـ Kaiser طلعت −55.1 و −53.6 و −54.2 dB، يعني قريب جداً من القانون.

## غلطة شائعة: الـ window غير الفلتر

الـ peak side lobe بتاع الـ **window** مش هو الـ side lobe بتاع **الفلتر**. مثلاً Hann نفسها −31.5 dB، بس الـ LPF المصمم بيها أعلى side lobe فيه −43.9 dB. السبب إن الـ response بتاع الفلتر بييجي من convolution، يعني تكامل على الـ side lobes اللي إشاراتها بتتبدل فبتلغي بعضها.

Bartlett استثناء: الـ spectrum بتاعها مش بيبقى سالب، فمفيش إلغاء، والرقمين قريبين (حوالي −26 dB).

## الفلتر بتاعك: HPF

المواصفات: Fs = 48000 Hz، و Cutoff = 10800 Hz، و Order = 50. بيعدّي من 10.8 kHz لـ 24 kHz ويمنع اللي تحتها.

**إجابة السؤال التاني (الحسابات):**

| Window | Peak side lobe للـ window (dB) | Main lobe (×π) | Main lobe (Hz) | أعلى side lobe للفلتر (dB) |
|---|---|---|---|---|
| Rectangular | −13.25 | 0.078 | 1882 | −21.4 |
| Bartlett | −26.43 | 0.160 | 3839 | −25.9 |
| Hamming | −42.31 | 0.164 | 3938 | −52.1 |
| Hann | −31.47 | 0.160 | 3839 | −43.9 |
| Blackman | −58.11 | 0.240 | 5760 | −75.3 |
| Kaiser (β = 5) | −37.37 | 0.151 | 3627 | −53.6 |

أرقام الـ windows نفسها زي الـ LPF بالظبط، لأن الطول و Fs واحد. اللي بيختلف شوية هو آخر عمود.

**إجابة السؤال الأول (الفرق بين الـ windows):**

![HPF](../figures/HPF_all.png)

- الرسمة تقريباً صورة معكوسة من الـ LPF، ونفس الترتيب بين الـ windows.
- Rectangular أحدّ نزول وأسوأ عزل (−21 dB)، و Blackman أحسن عزل (−75 dB) وأعرض transition.
- Hamming و Kaiser توازن كويس: −52 و −54 dB.

صور بلوك Digital Filter Design للفلتر ده: [Rectangular](../screenshots/HPF_Rectangular.png) · [Bartlett](../screenshots/HPF_Bartlett.png) · [Hamming](../screenshots/HPF_Hamming.png) · [Hann](../screenshots/HPF_Hann.png) · [Blackman](../screenshots/HPF_Blackman.png) · [Kaiser](../screenshots/HPF_Kaiser.png)

## ليه الـ HPF لازم order زوجي

لو الـ order فردي مع h(n) متماثل (Type II)، الـ response بيبقى صفر إجباري عند Fs/2. الـ HPF محتاج يعدّي التردد ده، فمينفعش. الـ order عندنا 50، زوجي (Type I)، فمفيش مشكلة.

## تقولي إيه في المناقشة (حوالي دقيقتين)

> قسنا لكل window حاجتين: عرض الـ main lobe، وارتفاع أعلى side lobe. الـ Rectangular عندها أضيق main lobe، 0.078π، بس أعلى side lobe فيها −13 dB. الـ Blackman العكس: side lobe −58 dB، بس الـ main lobe أعرض 3 مرات. Bartlett و Hann و Hamming عرضهم متقارب، حوالي 0.16π، بس Hamming أحسنهم في الـ side lobe، −42 dB. الـ Kaiser مميزة لأن فيها β نتحكم بيها، وعند β = 5 الـ main lobe أضيق من Hamming. يعني مفيش window أحسن في كل حاجة، ده trade-off. والـ HPF أكّد ده: العزل من 21 dB مع Rectangular لـ 75 dB مع Blackman. والـ order لازم يبقى زوجي في الـ HPF. وأحمد هيوريكم حسبناها إزاي في الكود.

## أسئلة متوقعة

**1. ليه Hann و Hamming مختلفين وهما شبه بعض؟**
أطراف Hamming عند 0.08 بدل صفر، وده بيلغي جزء كبير من أول side lobe. فأعلى side lobe −42 بدل −31 dB.

**2. ليه الـ side lobes بالـ dB في الـ BPF نفس الـ LPF تقريباً؟**
لأنها بتعتمد على شكل الـ window مش طولها. الطول بيغيّر عرض الـ main lobe بس.

**3. ليه الـ main lobe في الـ BPF أضيق؟**
الطول 201 بدل 51، والعرض بيتناسب عكسياً مع الطول، فأضيق حوالي 4 مرات بالـ rad/sample.

**4. لو زودنا β في الـ Kaiser إيه اللي يحصل؟**
الـ side lobes تنزل، والـ main lobe يوسع، والـ transition يبقى أعرض.

**5. إيه أحسن window؟**
حسب المطلوب. لو العزل أهم حاجة: Blackman. لو عايز توازن: Hamming أو Kaiser. لو عايز أضيق transition ومش فارق العزل: Rectangular.

[رجوع للتقسيم](README.md) · [اللي بعده: الكود](3_Ahmed_Code_Simulink.md)

</div>
