<div dir="rtl">

# 1. النظرية والـ LPF

**Ahmed**

**جزئك:** تفتح المناقشة، وتشرح النظرية (FIR، و linear phase، و window method، و Gibbs، وليه الـ order زوجي في الـ HPF)، وبعدها الـ **Low Pass Filter** بالـ 6 windows بتوعه وإجابة السؤالين عليه.

## يعني إيه FIR

FIR = Finite Impulse Response، يعني الـ impulse response طوله محدود. لو الـ order = M، فعدد المعاملات (taps) = M + 1.

</div>

```
y(n) = h(0)x(n) + h(1)x(n-1) + ... + h(M)x(n-M)
```

<div dir="rtl">

مميزاته:

- **Stable دايماً:** مفيش feedback، وكل الـ poles عند الصفر.
- **Linear phase:** لو h(n) متماثل، كل الترددات بتتأخر نفس المدة، فشكل الإشارة في الـ passband مش بيتشوّه.
- **عيبه:** محتاج order أعلى من الـ IIR عشان يوصل لنفس الحدة.

## الـ linear phase والتأخير

التأخير = M/2 sample:

- LPF و HPF: 50/2 = 25 sample، يعني 25/48000 ≈ 0.52 ms.
- BPF: 200/2 = 100 sample، يعني 100/1200 ≈ 83.3 ms.

الـ 6 windows متماثلة، فالـ linear phase بيفضل موجود في الـ 18 فلتر.

## خطوات الـ window method

1. نبدأ بالفلتر المثالي: 1 في الـ passband و 0 بره.
2. نجيب الـ impulse response بتاعه بالـ inverse DTFT. للـ LPF بيطلع sinc:

</div>

```
hd(n) = sin(wc*n) / (pi*n)
```

<div dir="rtl">

3. الـ sinc طوله لا نهائي و non-causal، فبنزحلقه M/2 sample.
4. بنضربه في window طولها M + 1:

</div>

```
h(n) = hd(n - M/2) * w(n),   n = 0 ... M
```

<div dir="rtl">

الضرب في الـ time بيقابله convolution في الـ frequency. يعني الحد الحاد بتاع الفلتر المثالي بيتمسح بشكل الـ spectrum بتاع الـ window. ومن هنا:

- الـ main lobe بيعمل الـ **transition band**.
- الـ side lobes بتعمل الـ **ripple** في الـ passband والتسريب في الـ stopband.

## ظاهرة Gibbs

لو قطعنا الـ sinc مرة واحدة (Rectangular window)، بيطلع ripple جنب الـ cutoff. زيادة الـ order بتضيّق الـ ripple وتقرّبه من الـ cutoff، بس أعلى قيمة فيه مش بتقل. الحل إننا نستخدم window بتنزل تدريجياً عند الأطراف.

شوفها في الـ Rectangular (الخط الأزرق الغامق) جنب 10.8 kHz:

![LPF all windows](../figures/LPF_all.png)

## الـ normalized cutoff

MATLAB بيقسم التردد على Fs/2:

- LPF و HPF: 10800 / 24000 = 0.45
- BPF: 200/600 = 0.333 و 400/600 = 0.667

والـ cutoff هنا هو نقطة الـ **−6 dB** مش −3 dB.

## ليه الـ HPF لازم order زوجي

لو الـ order فردي مع h(n) متماثل (Type II)، الـ response بيبقى صفر إجباري عند Fs/2. الـ HPF محتاج يعدّي التردد ده، فمينفعش. الـ order عندنا 50، زوجي (Type I)، فمفيش مشكلة.

## الفلتر بتاعك: LPF

المواصفات: Fs = 48000 Hz، و Cutoff = 10800 Hz، و Order = 50. بيعدّي من 0 لـ 10.8 kHz ويمنع اللي فوقها.

**إجابة السؤال التاني (الحسابات):**

| Window | Peak side lobe للـ window (dB) | Main lobe (×π) | Main lobe (Hz) | أعلى side lobe للفلتر (dB) |
|---|---|---|---|---|
| Rectangular | −13.25 | 0.078 | 1882 | −20.4 |
| Bartlett | −26.43 | 0.160 | 3839 | −26.2 |
| Hamming | −42.31 | 0.164 | 3938 | −54.8 |
| Hann | −31.47 | 0.160 | 3839 | −43.9 |
| Blackman | −58.11 | 0.240 | 5760 | −75.3 |
| Kaiser (β = 5) | −37.37 | 0.151 | 3627 | −55.1 |

**إجابة السؤال الأول (الفرق بين الـ windows)، من الرسمة اللي فوق:**

- Rectangular أسرع واحد ينزل، بس بيرجع يطلع لـ −20 dB.
- Bartlett عزله ضعيف برضه، حوالي −26 dB.
- Hamming و Kaiser في النص: نزول معقول وعزل حوالي −55 dB.
- Hann عزله −44 dB، بس الـ side lobes البعيدة بتنزل بسرعة.
- Blackman أبطأ واحد ينزل، بس أعلى side lobe فيه −75 dB.

صور بلوك Digital Filter Design للفلتر ده: [Rectangular](../screenshots/LPF_Rectangular.png) · [Bartlett](../screenshots/LPF_Bartlett.png) · [Hamming](../screenshots/LPF_Hamming.png) · [Hann](../screenshots/LPF_Hann.png) · [Blackman](../screenshots/LPF_Blackman.png) · [Kaiser](../screenshots/LPF_Kaiser.png)

## تقول إيه في المناقشة (حوالي دقيقتين)

> مشروعنا تصميم FIR filters بالـ window method. عندنا LPF و HPF بـ cutoff 10.8 kHz و order 50، و BPF من 200 لـ 400 Hz بـ order 200. كل فلتر صممناه بـ 6 windows، يعني 18 تصميم، وقارنّا بينهم. اخترنا FIR لأنه stable دايماً وبيدينا linear phase. الفلتر المثالي الـ impulse response بتاعه sinc طوله لا نهائي، فمينفعش يتنفّذ. الـ window method بتزحلق الـ sinc نص الـ order، وبعدين تضربه في window طولها محدود. الضرب ده في الـ frequency بيبقى convolution، فعرض الـ main lobe بتاع الـ window بيحدد الـ transition band، والـ side lobes بتحدد الـ ripple والـ attenuation. لو قطعنا الـ sinc فجأة بتظهر ظاهرة Gibbs، وعشان كده جرّبنا 6 windows. في الـ LPF، الـ Rectangular نزلت أسرع بس العزل 20 dB بس، والـ Blackman وصلت 75 dB بس بـ transition أعرض. والـ order عندنا زوجي، وده شرط في الـ HPF عشان الـ response ميبقاش صفر عند نص Fs. وسارة هتشرح نفّذنا ده إزاي في الكود والـ Simulink.

## أسئلة متوقعة

**1. ليه FIR مش IIR؟**
عشان stable دايماً وسهل نعمله linear phase. الـ IIR order أقل، بس الـ phase بتاعه مش linear.

**2. إيه الفرق بين الـ order وعدد الـ taps؟**
عدد الـ taps = order + 1. يعني 51 للـ LPF والـ HPF، و 201 للـ BPF.

**3. ليه بنزحلق الـ sinc بـ M/2؟**
عشان يبقى causal ومتماثل حوالين النص. والزحلقة دي هي نفسها التأخير الثابت بتاع الفلتر.

**4. هل زيادة الـ order بتشيل Gibbs؟**
لأ. الـ ripple بيضيق وبيقرب من الـ cutoff، بس أعلى قيمة بتفضل تقريباً زي ما هي. لازم نغيّر الـ window.

**5. الـ gain كام عند الـ cutoff بالظبط؟**
حوالي −6 dB، يعني نص الـ amplitude، وده طبيعي في الـ window method.

[رجوع للتقسيم](README.md) · [اللي بعده: الكود](2_Sara_Code_Simulink.md)

</div>
