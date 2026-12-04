#!/usr/bin/env python3
"""Generate a one-page executive summary as DOCX."""

from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import nsdecls
from docx.oxml import parse_xml
import os

NAVY = RGBColor(0x0b, 0x25, 0x45)
GOLD = RGBColor(0xc9, 0xa2, 0x27)
DARK_GRAY = RGBColor(0x4a, 0x58, 0x68)
WHITE = RGBColor(0xff, 0xff, 0xff)
TEAL = RGBColor(0x0b, 0x8a, 0x73)

def set_rtl(p):
    pPr = p._p.get_or_add_pPr()
    bidi = parse_xml(f'<w:bidi {nsdecls("w")} w:val="1"/>')
    pPr.append(bidi)

def add_shading(cell, color):
    shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{color}" w:val="clear"/>')
    cell._tc.get_or_add_tcPr().append(shading)

doc = Document()
section = doc.sections[0]
section.page_width = Cm(21)
section.page_height = Cm(29.7)
section.top_margin = Cm(1.8)
section.bottom_margin = Cm(1.8)
section.left_margin = Cm(2)
section.right_margin = Cm(2)

style = doc.styles['Normal']
style.font.name = 'Arial'
style.font.size = Pt(11)

# Title
p = doc.add_paragraph()
set_rtl(p)
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = p.add_run('ملخص تنفيذي')
run.font.name = 'Arial'
run.font.size = Pt(24)
run.bold = True
run.font.color.rgb = NAVY

p = doc.add_paragraph()
set_rtl(p)
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = p.add_run('مشروع مُبْتَكِر MOBTAKIR')
run.font.name = 'Arial'
run.font.size = Pt(18)
run.bold = True
run.font.color.rgb = GOLD

p = doc.add_paragraph()
set_rtl(p)
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = p.add_run('فضاء الشباب للتعلم والممارسة والإبداع — ديوان مؤسسات الشباب، ولاية ميلة')
run.font.name = 'Arial'
run.font.size = Pt(12)
run.font.color.rgb = DARK_GRAY

# Gold divider
p = doc.add_paragraph()
set_rtl(p)
pPr = p._p.get_or_add_pPr()
border = parse_xml(
    f'<w:pBdr {nsdecls("w")}>'
    f'<w:bottom w:val="double" w:sz="6" w:space="1" w:color="c9a227"/>'
    f'</w:pBdr>'
)
pPr.append(border)

# Body
def heading(text):
    p = doc.add_paragraph()
    set_rtl(p)
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after = Pt(4)
    run = p.add_run(text)
    run.font.name = 'Arial'
    run.font.size = Pt(14)
    run.bold = True
    run.font.color.rgb = NAVY
    return p

def body(text, bold=False, size=11):
    p = doc.add_paragraph()
    set_rtl(p)
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p.paragraph_format.space_after = Pt(4)
    run = p.add_run(text)
    run.font.name = 'Arial'
    run.font.size = Pt(size)
    run.bold = bold
    return p

heading('التعريف بالمشروع')
body('مُبْتَكِر منصة تعليمية تفاعلية موجَّهة للشباب، تتيح اكتساب مهارات في ثمانية مجالات عبر مسارات منظَّمة في دروس واختبارات، مع نظام نقاط وشهادات إتمام موثقة. تتكوَّن من منصة ويب جاهزة للاستخدام وتطبيق أندرويد مُعدّ تقنياً (غير مُختبَر بعد).')

heading('الأهداف')
body('• تمكين الشباب من اكتساب مهارات القرن الحادي والعشرين في فضاء رقمي آمن.')
body('• توفير محتوى تعليمي تأسيسي باللغة العربية يربط المعرفة بالممارسة.')
body('• توثيق الإنجاز التعليمي بشهادات قابلة للتحقق.')

heading('الفئة المستهدفة')
body('الشباب في ولاية ميلة — جميع المسارات بمستوى «مبتدئ» لا تتطلب معرفة مسبقة. 29 مستخدماً مسجَّلاً حتى تاريخ التقرير.')

heading('أهم الوظائف')
body('• تسجيل الحساب وتسجيل الدخول واستعادة كلمة المرور.')
body('• 8 مسارات تعليمية — 171 درساً — 27 اختباراً — 91 سؤالاً.')
body('• اختبارات تفاعلية مع تصحيح فوري ومراجعة الإجابات.')
body('• نظام نقاط مع منع تكرار المكافآت.')
body('• إصدار شهادات PDF بتصميم احترافي مع QR code.')
body('• لوحة إدارة محتوى للمسؤولين والمحررين.')
body('• ملف شخصي مع رفع الصور.')

heading('الحالة الحالية')
body('المنصة جاهزة للاستخدام على الويب. البناء ناجح، 5 اختبارات برمجية تمر، المحتوى منشور بالكامل (8 مسارات، 57 وحدة، 171 درساً). قاعدة البيانات مُعدَّة بالكامل: 23 جدولاً، 6 إجراءات مخزنة، 71 سياسة أمان (RLS). تطبيق الأندرويد مُعدّ تقنياً عبر Capacitor لكنه غير مُختبَر على جهاز حقيقي ولا توجد نسخة APK/AAB جاهزة. صفحة التحقق العام من الشهادات غير متوفرة (الدالة موجودة في قاعدة البيانات لكن لا توجد واجهة مستخدم لها). الإشعارات والإنجازات والأنشطة غير مكتملة في الواجهة.')

heading('التقنيات')
body('React 18 + TypeScript 5 + Vite 5 | PostgreSQL عبر Supabase | Supabase Auth | jsPDF | Capacitor 8 | Vitest')

# Stats table
heading('إحصائيات سريعة')
table = doc.add_table(rows=4, cols=4)
table.style = 'Table Grid'

stats = [
    ['8', 'مسارات', '171', 'دروس'],
    ['27', 'اختبارات', '91', 'أسئلة'],
    ['23', 'جداول', '71', 'سياسات RLS'],
    ['29', 'مستخدمون', '5', 'اختبارات برمجية'],
]
for r_idx, row in enumerate(stats):
    for c_idx, val in enumerate(row):
        cell = table.rows[r_idx].cells[c_idx]
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = p.add_run(val)
        run.font.name = 'Arial'
        run.font.size = Pt(12)
        if c_idx % 2 == 0:
            run.bold = True
            run.font.color.rgb = NAVY if c_idx == 0 else GOLD
        if c_idx == 0:
            add_shading(cell, 'eef4f7')

out_path = os.path.join(os.path.dirname(__file__), '..', 'docs', 'الملخص_التنفيذي.docx')
doc.save(out_path)
print(f'Executive summary created: {out_path}')
