# Bewerbung Studio — Roadmap

الحالة: [x] تنفيذ مكتمل في النسخة المرجعية؛ [ ] مخطط/غير مكتمل. نجاح كل اختبار مرتبط بحالة التحقق في CURRENT_STATE. ترتيب التنفيذ بعد المرحلة الحالية مقترحٌ مستند إلى الخطة السابقة والتبعيات، ويؤكد قبل البدء بكل مرحلة.

## 1. Foundation — مكتملة
- [x] Flutter Windows foundation، AppShell، Navigation، Design System المركزي ومبدّل لغة DE/EN وحفظ اللغة.
- [x] Local storage، JSON services، إعداد Riverpod وProfileStorageService المشترك.
- [x] PDF technical prototype: MultiPage DIN A4، معاينة تناسب مساحة النافذة، دمج مرفقات تجريبية وحفظ PDF.

## 2. My Data — مكتملة ضمن النطاق الحالي
- [x] Personal Data: نموذج وValidation، حفظ بيانات الاتصال/الملخص والصورة الشخصية ودمج PDF.
- [x] Skills: إدارة العناصر وDraft/Save/Discard والتفعيل والترتيب وتوليد PDF.
- [x] Languages: إدارة البيانات ودمج PDF.
- [x] Work Experience: إدارة الخبرات ودمج PDF.
- [x] Education & Training: إدارة التعليم والتدريب ودمج PDF.
- [x] Projects: إدارة المشاريع، صورة اختيارية بثلاث نسب ومعالجة الصور، التفعيل والترتيب والحفظ وإدراج المشاريع والصور والروابط في PDF.
- [x] Certificates / Zeugnisse — إدارة الشهادات ومعاينتها وحفظها ودمج الملفات النشطة بالترتيب بدل المرفقات الثابتة.
- [x] Custom Sections / Eigene Abschnitte — عنوان ونص عادي متعدد الأسطر، إدارة الأقسام وترتيبها وتصديرها مع امتداد النص عبر الصفحات.

## 3. Anschreiben / Cover Letter — مكتملة ومقبولة يدويًا
- [x] تأكيد المستخدم بعد التجربة العملية للمحرر والحفظ والتراجع وإعادة التشغيل، وتعديل الاسم وتجربة التوقيع بخلفيات رمادية وظلال وإضاءة متفاوتة وإزالته وإعادة استخدامه.
- [x] تأكيد المستخدم لمقاس الخط التكيفي وتعدد صفحات الخطاب وظهور التوقيع مرة واحدة في النهاية، مع تنبيه غير مانع للمعاينة والتصدير على Windows.
- يظل اختيار المحتوى المهني عبر `isActive` والترتيب المحفوظ في My Data. لا توجد مرحلة Application Selection أو ملفات طلبات متعددة.

## 4. Document Designs — القوالب العشرة وتخصيص الألوان مكتملة ومقبولة يدويًا
- [x] تنفيذ أساس القوالب وقالب Classic وصفحة Design مع المعاينة واللون والحفظ والتراجع.
- [x] تنفيذ اختيار مستقل بين غلاف القالب وغلاف مخصص وبدون غلاف.
- [x] أكد المستخدم نجاح جميع اختبارات القبول اليدوي واعتمد التصميم المرئي.
- [x] Batch 1: Modern وMinimal وExecutive — **Completed — Manual Acceptance Passed**.
- [x] القبول اليدوي للتصاميم الثلاثة بعد إعادة التصميم وفق المراجع المعتمدة في Windows Design/PDF Export.
- [x] Batch 2: Creative وTechnical وElegant — **Completed — Manual Acceptance Passed**.
- [x] القبول اليدوي لقوالب Batch 2 في Windows Design/PDF Export.
- [x] تحسينات التصميم وتقسيم الصفحات للقوالب السبعة — **Completed — Manual Acceptance Passed**.
- [x] Final Batch: Corporate وAcademic وBold — **Completed — Manual Acceptance Passed**.
- [x] القبول اليدوي لقوالب الدفعة الأخيرة في Windows Design/PDF Export.
- [x] تخصيص ألوان القوالب والنصوص — **Completed — Manual Acceptance Passed**.

## 5. Dashboard / Home — مكتملة ومقبولة يدويًا
- [x] Dashboard / Home — **Completed — Manual Acceptance Passed**. يشمل القبول الوظائف والتحسين المرئي.

## 6. Settings, Backup & Restore — مكتملة ومقبولة يدويًا
- [x] Settings, Backup & Restore — **Completed — Manual Acceptance Passed**.
- [x] اكتمل التطوير الوظيفي لـV1.0.

## 7. Final Quality Assurance — مكتملة ومقبولة يدويًا
- [x] Final QA Improvements — **Completed — Manual Acceptance Passed**.
- [x] Final QA — Second Refinement Round — **Completed — Manual Acceptance Passed**.
- [x] Final QA — Third PDF Layout Refinement — **Completed — Manual Acceptance Passed**.
- [x] Projects Page Design — Phase 1 (Modern, Minimal, Executive) — **Completed — Manual Acceptance Passed**.
- [x] Projects Page Design — Phase 2 (Classic, Creative, Technical, Elegant, Corporate, Academic, Bold) — **Completed — Manual Acceptance Passed**.
- [x] Skill Categories مع جولة تحسين عرض التصنيفات في PDF — **Completed — Manual Acceptance Passed**. نجح `flutter analyze` دون ملاحظات و`flutter test` (663 اختبارًا) وبناء Windows Debug، واعتمد المستخدم التصاميم العشرة وإدارة التصنيفات والنسخ الاحتياطي واستعادة البيانات المحذوفة. الحدود غير المانعة مسجلة في `CURRENT_STATE.md`.

## 8. Final Release Preparation — V1.0
- [x] Application Identity — **Completed — Manual Acceptance Passed**. نجح القبول المرئي للهوية المعتمدة.
- [x] Persistent Storage Stability — **Completed — Manual Acceptance Passed**. فُتحت البيانات الموجودة من المسار الدائم. يجب على المثبّت والترقيات الحفاظ على مخزن AppData لكل مستخدم.
- [ ] **Release Privacy Audit & Windows Release Build** — المحطة التالية.
- [ ] التحقق من استعادة نسخة ZIP أُنشئت على جهاز إلى جهاز Windows آخر.
- [ ] اختبار مسار كامل: إدخال البيانات وحفظها، تحرير الخطاب، اختيار التصميم، معاينة PDF ودمج الشهادات والحفظ على Windows.
- [ ] Regression وتحليل الكود، فحص اللغة والتخزين والملفات وسلامة PDF وتجهيز إصدار Windows بموافقة المستخدم.
- البنود غير المانعة المسجلة في `CURRENT_STATE.md` (تصنيف أطول من نصف صفحة يُقسَّم مع تكرار عنوانه، ومساحة مهدرة حتى 20% عند نقل تصنيف كامل، و`categoryId` معلّق يُقرأ كغير مصنّف) لا تمنع الإصدار.

## Later — ليست جزءًا من MVP
- عدة طلبات/Profiles محفوظة، منصات أخرى، محرر تصميم حر أو إضافات آلية؛ لا تنفذ دون قرار جديد.
