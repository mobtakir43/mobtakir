#!/usr/bin/env python3
"""Generate the official technical card as DOCX with RTL Arabic formatting."""

from docx import Document
from docx.shared import Pt, Cm, Inches, RGBColor, Emu
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml.ns import qn, nsdecls
from docx.oxml import parse_xml
import os

NAVY = RGBColor(0x0b, 0x25, 0x45)
GOLD = RGBColor(0xc9, 0xa2, 0x27)
TEAL = RGBColor(0x0b, 0x8a, 0x73)
DARK_GRAY = RGBColor(0x4a, 0x58, 0x68)
WHITE = RGBColor(0xff, 0xff, 0xff)

def set_rtl(paragraph):
    """Set paragraph direction to RTL."""
    pPr = paragraph._p.get_or_add_pPr()
    bidi = parse_xml(f'<w:bidi {nsdecls("w")} w:val="1"/>')
    pPr.append(bidi)

def set_table_rtl(table):
    """Set table direction to RTL."""
    tbl = table._tbl
    tblPr = tbl.tblPr if tbl.tblPr is not None else tbl.get_or_add_tblPr()
    bidi = parse_xml(f'<w:bidiVisual {nsdecls("w")} w:val="1"/>')
    tblPr.append(bidi)

def add_shading(cell, color):
    """Add background shading to a table cell."""
    shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{color}" w:val="clear"/>')
    cell._tc.get_or_add_tcPr().append(shading)

def add_styled_heading(doc, text, level=1, color=NAVY, size=None):
    p = doc.add_paragraph()
    set_rtl(p)
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    run = p.add_run(text)
    run.font.name = 'Arial'
    run.font.color.rgb = color
    run.bold = True
    if size:
        run.font.size = Pt(size)
    else:
        run.font.size = Pt(16 - (level - 1) * 2)
    # Add bottom border for level 1
    if level == 1:
        pPr = p._p.get_or_add_pPr()
        border = parse_xml(
            f'<w:pBdr {nsdecls("w")}>'
            f'<w:bottom w:val="single" w:sz="8" w:space="4" w:color="c9a227"/>'
            f'</w:pBdr>'
        )
        pPr.append(border)
    return p

def add_rtl_paragraph(doc, text, bold=False, size=11, color=None, space_after=6):
    p = doc.add_paragraph()
    set_rtl(p)
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p.paragraph_format.space_after = Pt(space_after)
    run = p.add_run(text)
    run.font.name = 'Arial'
    run.font.size = Pt(size)
    run.bold = bold
    if color:
        run.font.color.rgb = color
    return p

def add_bullet(doc, text, bold_prefix=None):
    p = doc.add_paragraph()
    set_rtl(p)
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p.paragraph_format.right_indent = Cm(0.5)
    p.paragraph_format.space_after = Pt(3)
    # Add bullet character
    if bold_prefix:
        run = p.add_run(bold_prefix + ' ')
        run.font.name = 'Arial'
        run.font.size = Pt(11)
        run.bold = True
        run.font.color.rgb = NAVY
    run = p.add_run('• ' + text)
    run.font.name = 'Arial'
    run.font.size = Pt(11)
    return p

def add_table(doc, headers, rows, header_color='0b2545'):
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_rtl(table)
    table.style = 'Table Grid'

    # Header row
    for i, header in enumerate(headers):
        cell = table.rows[0].cells[i]
        add_shading(cell, header_color)
        p = cell.paragraphs[0]
        set_rtl(p)
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = p.add_run(header)
        run.font.name = 'Arial'
        run.font.size = Pt(10)
        run.bold = True
        run.font.color.rgb = WHITE

    # Data rows
    for r_idx, row_data in enumerate(rows):
        for c_idx, cell_text in enumerate(row_data):
            cell = table.rows[r_idx + 1].cells[c_idx]
            p = cell.paragraphs[0]
            set_rtl(p)
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER if c_idx > 0 else WD_ALIGN_PARAGRAPH.RIGHT
            run = p.add_run(str(cell_text))
            run.font.name = 'Arial'
            run.font.size = Pt(10)
            if r_idx % 2 == 1:
                add_shading(cell, 'f0f4f8')
    return table

def main():
    doc = Document()

    # Page setup — A4
    section = doc.sections[0]
    section.page_width = Cm(21)
    section.page_height = Cm(29.7)
    section.top_margin = Cm(2.5)
    section.bottom_margin = Cm(2.5)
    section.left_margin = Cm(2.5)
    section.right_margin = Cm(2.5)

    # Set default font
    style = doc.styles['Normal']
    style.font.name = 'Arial'
    style.font.size = Pt(11)

    # Title block
    title_p = doc.add_paragraph()
    set_rtl(title_p)
    title_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = title_p.add_run('البطاقة التقنية الرسمية')
    run.font.name = 'Arial'
    run.font.size = Pt(22)
    run.bold = True
    run.font.color.rgb = NAVY

    sub_p = doc.add_paragraph()
    set_rtl(sub_p)
    sub_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = sub_p.add_run('مشروع مُبْتَكِر MOBTAKIR')
    run.font.name = 'Arial'
    run.font.size = Pt(18)
    run.bold = True
    run.font.color.rgb = GOLD

    tagline_p = doc.add_paragraph()
    set_rtl(tagline_p)
    tagline_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = tagline_p.add_run('فضاء الشباب للتعلم والممارسة والإبداع')
    run.font.name = 'Arial'
    run.font.size = Pt(13)
    run.font.color.rgb = DARK_GRAY

    # Divider
    div_p = doc.add_paragraph()
    set_rtl(div_p)
    div_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    pPr = div_p._p.get_or_add_pPr()
    border = parse_xml(
        f'<w:pBdr {nsdecls("w")}>'
        f'<w:bottom w:val="double" w:sz="6" w:space="1" w:color="c9a227"/>'
        f'</w:pBdr>'
    )
    pPr.append(border)

    doc.add_paragraph()

    # 1. اسم المشروع
    add_styled_heading(doc, '1. اسم المشروع', level=1)
    add_rtl_paragraph(doc, 'مُبْتَكِر (MOBTAKIR) — فضاء الشباب للتعلم والممارسة والإبداع', bold=True, size=12)

    # 2. وصف مختصر
    add_styled_heading(doc, '2. وصف مختصر', level=1)
    add_rtl_paragraph(doc, 'منصة تعليمية تفاعلية موجَّهة للشباب، تتيح اكتساب مهارات في ثمانية مجالات عبر مسارات منظَّمة في دروس واختبارات، مع نظام نقاط وشهادات إتمام موثقة. تتكوَّن من منصة ويب وتطبيق أندرويد (مُعدّ تقنياً)، وتخدم حالياً 29 مستخدماً مسجَّلاً مع 171 درساً و27 اختباراً.')

    # 3. الأهداف
    add_styled_heading(doc, '3. الأهداف', level=1)
    add_rtl_paragraph(doc, 'الأهداف العامة', bold=True, size=12, color=NAVY)
    add_bullet(doc, 'تمكين الشباب من اكتساب مهارات القرن الحادي والعشرين في فضاء رقمي آمن.')
    add_bullet(doc, 'توفير محتوى تعليمي تأسيسي باللغة العربية يربط المعرفة بالممارسة.')
    add_bullet(doc, 'توثيق الإنجاز التعليمي بشهادات قابلة للتحقق.')
    add_rtl_paragraph(doc, 'الأهداف الخاصة', bold=True, size=12, color=NAVY)
    add_bullet(doc, 'تقديم 8 مسارات تعليمية في مجالات متنوعة (برمجة، ذكاء اصطناعي، ريادة أعمال، قيادة، وغيرها).')
    add_bullet(doc, 'متابعة تقدم المتعلم درساً بدرس مع نظام اختبارات تفاعلي.')
    add_bullet(doc, 'منح نقاط تحفيزية تُحتسب مرة واحدة لكل إنجاز.')
    add_bullet(doc, 'إصدار شهادات PDF موثقة برمز QR عند إكمال المسار.')

    # 4. الفئة المستهدفة
    add_styled_heading(doc, '4. الفئة المستهدفة', level=1)
    add_rtl_paragraph(doc, 'الشباب (الفئة العمرية غير محددة بدقة في المشروع؛ جميع المسارات بمستوى «مبتدئ»).')

    # 5. الخدمات والوظائف
    add_styled_heading(doc, '5. الخدمات والوظائف', level=1)
    services = [
        'تسجيل الحساب والمصادقة واستعادة كلمة المرور.',
        'تصفح المسارات التعليمية والبحث فيها.',
        'دراسة الدروس (أهداف، شرح، أمثلة، أنشطة عملية، مراجعة، موارد).',
        'اختبارات تفاعلية مع تصحيح فوري ومراجعة الإجابات.',
        'متابعة التقدم ونسبة الإكمال لكل مسار.',
        'نظام نقاط مع منع تكرار المكافآت.',
        'إصدار وتحميل شهادات PDF بتصميم احترافي.',
        'ملف شخصي مع صورة وبيانات.',
        'إنشاء وحفظ المشاريع كمسودات.',
        'لوحة إدارة المحتوى (للمسؤولين والمحررين).',
    ]
    for s in services:
        add_bullet(doc, s)

    # 6. مكونات المشروع
    add_styled_heading(doc, '6. مكونات المشروع', level=1)
    add_rtl_paragraph(doc, 'منصة الويب', bold=True, size=12, color=NAVY)
    add_bullet(doc, 'تطبيق صفحة واحدة (SPA) مبني بـ React + TypeScript.')
    add_bullet(doc, '14 صفحة/واجهة وظيفية.')
    add_bullet(doc, 'تصميم متجاوب يدعم الحاسوب والهاتف.')
    add_bullet(doc, 'دعم كامل للغة العربية واتجاه RTL.')
    add_rtl_paragraph(doc, 'تطبيق الهاتف المحمول', bold=True, size=12, color=NAVY)
    add_bullet(doc, 'تطبيق أندرويد مغلَّف عبر Capacitor (تطبيق ويب مغلف، ليس تطبيقاً أصلياً).')
    add_bullet(doc, 'معرّف التطبيق: dz.mila.mobtakir — الإصدار 1.0.')
    add_bullet(doc, 'يتصل بنفس قاعدة البيانات والخدمات الخلفية.')
    add_bullet(doc, 'الحالة: مُعدّ تقنياً، غير مُختبَر على جهاز، غير منشور. لا توجد نسخة APK أو AAB جاهزة.')

    # 7. التقنيات المستخدمة
    add_styled_heading(doc, '7. التقنيات المستخدمة', level=1)
    tech_headers = ['المجال', 'التقنية']
    tech_rows = [
        ['الواجهة الأمامية', 'React 18'],
        ['لغة البرمجة', 'TypeScript 5'],
        ['أداة البناء', 'Vite 5'],
        ['التنسيق', 'CSS مخصص + Tailwind CSS 3'],
        ['قاعدة البيانات', 'PostgreSQL (عبر Supabase)'],
        ['المصادقة', 'Supabase Auth'],
        ['التخزين', 'Supabase Storage'],
        ['الأيقونات', 'Lucide React'],
        ['توليد PDF', 'jsPDF 4 + Canvas API'],
        ['توليد QR', 'مكتبة مكتوبة من الصفر (Reed-Solomon)'],
        ['تطبيق الهاتف', 'Capacitor 8 (Android)'],
        ['الاختبارات', 'Vitest 2 + Testing Library'],
        ['فحص الكود', 'ESLint 9'],
    ]
    add_table(doc, tech_headers, tech_rows)

    # 8. البنية التقنية
    add_styled_heading(doc, '8. البنية التقنية', level=1)
    add_bullet(doc, 'الواجهة: تطبيق React يحمّل البيانات مباشرة من Supabase عبر مكتبة @supabase/supabase-js.', '•')
    add_bullet(doc, 'الخادم: لا يوجد خادم وسيط — التطبيق يتصل مباشرة بقاعدة البيانات عبر REST API.', '•')
    add_bullet(doc, 'المنطق الحساس: مُنفَّذ كدوال PostgreSQL (RPC) مع صلاحيات SECURITY DEFINER.', '•')
    add_bullet(doc, 'الأمان: Row Level Security مُفعَّل على جميع الجداول الـ23 مع 71 سياسة وصول.', '•')

    # 9. متطلبات التشغيل
    add_styled_heading(doc, '9. متطلبات التشغيل', level=1)
    add_bullet(doc, 'متصفح ويب حديث يدعم JavaScript ES2020+ (Chrome, Firefox, Safari, Edge).')
    add_bullet(doc, 'اتصال بالإنترنت (التطبيق يتصل بقاعدة البيانات السحابية).')
    add_bullet(doc, 'لحساب المسؤول: بريد مسجَّل في قائمة admin_allowlist.')
    add_bullet(doc, 'لتطبيق أندرويد: Android 5.0+ (SDK 21+).')

    # 10. حالة الإنجاز
    add_styled_heading(doc, '10. حالة الإنجاز والجاهزية', level=1)
    status_headers = ['المكوّن', 'الحالة']
    status_rows = [
        ['منصة الويب', 'جاهزة للاستخدام'],
        ['قاعدة البيانات', 'مُعدَّة بالكامل (23 جدولاً، 8 مسارات، 171 درساً)'],
        ['نظام المصادقة', 'مكتمل'],
        ['المسارات التعليمية', 'مكتملة (محتوى منشور)'],
        ['الاختبارات', 'مكتملة (27 اختباراً، 91 سؤالاً)'],
        ['النقاط والإنجازات', 'مكتمل للنقاط، غير مكتمل لعرض الإنجازات'],
        ['الشهادات', 'مكتمل للإصدار والتحميل، غير مكتمل للتحقق العام'],
        ['لوحة الإدارة', 'مكتملة جزئياً (لا تدعم الأسئلة)'],
        ['تطبيق الأندرويد', 'مُعدّ غير مُختبَر (لا توجد نسخة APK/AAB)'],
        ['الاختبارات البرمجية', '5 اختبارات ناجحة'],
        ['البناء (Build)', 'ناجح'],
    ]
    add_table(doc, status_headers, status_rows)

    # 11. الموارد والشروط
    add_styled_heading(doc, '11. الموارد والشروط اللازمة للتشغيل والصيانة', level=1)
    add_bullet(doc, 'مشروع Supabase نشط (قاعدة بيانات + مصادقة + تخزين).')
    add_bullet(doc, 'متغيرات البيئة: VITE_SUPABASE_URL و VITE_SUPABASE_ANON_KEY.')
    add_bullet(doc, 'مسؤول تقني لإدارة المحتوى وإدخال الأسئلة (حالياً عبر قاعدة البيانات).')
    add_bullet(doc, 'لاختبار ونشر تطبيق أندرويد: Android Studio + Gradle + جهاز اختبار.')
    add_bullet(doc, 'لإصدار الشهادات: متصفح يدعم Canvas API.')

    # 12. نقاط القوة
    add_styled_heading(doc, '12. نقاط القوة والقيمة المضافة', level=1)
    add_bullet(doc, 'محتوى تعليمي تأسيسي كامل بالعربية (171 درساً في 8 مسارات).')
    add_bullet(doc, 'نظام أمان متقدم (RLS + SECURITY DEFINER + منع تكرار النقاط).')
    add_bullet(doc, 'شهادات احترافية بتصميم ذهبي/كحلي مع QR code مولَّد محلياً.')
    add_bullet(doc, 'اختبارات تفاعلية مع خلط الخيارات ومراجعة الإجابات.')
    add_bullet(doc, 'تصميم متجاوب يدعم الهاتف والحاسوب.')
    add_bullet(doc, 'تغليف كتطبيق أندرويد جاهز تقنياً.')
    add_bullet(doc, 'اختبارات برمجية تضمن جودة منطق إتمام الدروس.')

    # 13. آفاق التطوير
    add_styled_heading(doc, '13. آفاق التطوير', level=1)
    add_bullet(doc, 'إضافة صفحة تحقق عامة من الشهادات.')
    add_bullet(doc, 'تفعيل نظام الإشعارات.')
    add_bullet(doc, 'إضافة إدارة الأسئلة لواجهة الإدارة.')
    add_bullet(doc, 'نشر تطبيق الأندرويد في متجر Google Play.')
    add_bullet(doc, 'دعم اللغة الفرنسية.')
    add_bullet(doc, 'إضافة محتوى بمستويات متقدمة.')
    add_bullet(doc, 'لوحة تحليلات للمسؤولين.')

    # 14. معلومات إضافية
    add_styled_heading(doc, '14. معلومات إضافية', level=1)
    info_headers = ['البند', 'القيمة']
    info_rows = [
        ['الجهة المُصدِرة', 'ديوان مؤسسات الشباب — ولاية ميلة'],
        ['تطوير المحتوى', 'أهراو زياد (مدرّب — منصة مُبْتَكِر)'],
        ['رقم إصدار التطبيق', '1.0'],
        ['عدد الجداول في قاعدة البيانات', '23'],
        ['عدد الإجراءات المخزنة (RPC)', '6'],
        ['عدد سياسات الأمان (RLS)', '71'],
        ['إجمالي المدة التعليمية المقدرة', '3,420 دقيقة (~57 ساعة)'],
    ]
    add_table(doc, info_headers, info_rows)

    # Save
    out_path = os.path.join(os.path.dirname(__file__), '..', 'docs', 'البطاقة_التقنية_الرسمية.docx')
    doc.save(out_path)
    print(f'DOCX created: {out_path}')

if __name__ == '__main__':
    main()
