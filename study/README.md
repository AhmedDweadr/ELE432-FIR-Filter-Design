<div dir="rtl">

# تقسيم المذاكرة – ELE432 Final Project

| الترتيب | الطالب | الجزء | الملف |
|---|---|---|---|
| 1 | Ahmed | المقدمة + **النظرية** (FIR، linear phase، window method، Gibbs، order الـ HPF) + **LPF** | [1_Ahmed_Theory_LPF.md](1_Ahmed_Theory_LPF.md) |
| 2 | Sara | **الكود والـ Simulink** للـ 3 فلاتر | [2_Sara_Code_Simulink.md](2_Sara_Code_Simulink.md) |
| 3 | Veronica | **HPF** + الفرق بين الـ 6 windows | [3_Veronica_HPF_Windows.md](3_Veronica_HPF_Windows.md) |
| 4 | Emad | **BPF** + مقارنة النتايج والخلاصة | [4_Emad_BPF_Results.md](4_Emad_BPF_Results.md) |

الترتيب ده هو ترتيب الكلام في المناقشة.

## اللي لازم الأربعة يعرفوه

المحاضر ممكن يسأل أي حد في أي جزء، فكل واحد يذاكر ملفه كويس ويقرا الباقي مرة.

1. **المطلوب:** 3 فلاتر × 6 windows = 18 تصميم.

| الفلتر | Fs (Hz) | Cutoff (Hz) | Order | عدد الـ taps |
|---|---|---|---|---|
| LPF | 48000 | 10800 | 50 | 51 |
| HPF | 48000 | 10800 | 50 | 51 |
| BPF | 1200 | 200 – 400 | 200 | 201 |

2. **الفكرة:** بنضرب الـ impulse response المثالي في window عشان يبقى طوله محدود.
3. **الـ main lobe** بتاع الـ window بيحدد عرض الـ transition band. كل ما يوسع، الفلتر ينزل أبطأ.
4. **الـ side lobes** بتاعة الـ window بتحدد الـ ripple والـ stopband attenuation. كل ما تنزل، العزل يبقى أحسن.
5. **الـ trade-off:** مع نفس الطول، الـ window اللي بتنزّل الـ side lobes بتوسّع الـ main lobe. Rectangular أضيق واحدة وأسوأ عزل، و Blackman أوسع واحدة وأحسن عزل.
6. **الـ order** بيضيّق الـ transition، بس تقريباً مش بيغيّر مستوى الـ side lobes بالـ dB.

الأرقام كلها في [results.csv](../results.csv)، والتقرير الكامل في [ELE432_Report.pdf](../ELE432_Report.pdf).

</div>
