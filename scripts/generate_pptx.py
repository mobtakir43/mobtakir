#!/usr/bin/env python3
"""Generate a professional 12-slide PPTX presentation for MOBTAKIR."""

from pptx import Presentation
from pptx.util import Inches, Pt, Emu, Cm
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.oxml.ns import qn, nsdecls
from pptx.oxml import parse_xml
import os

# Brand colors
NAVY = RGBColor(0x0b, 0x25, 0x45)
NAVY_MID = RGBColor(0x12, 0x4b, 0x70)
TEAL = RGBColor(0x00, 0x80, 0x80)
TEAL_BRIGHT = RGBColor(0x10, 0xb9, 0x81)
GOLD = RGBColor(0xc9, 0xa2, 0x27)
GOLD_LIGHT = RGBColor(0xf8, 0xc6, 0x5c)
IVORY = RGBColor(0xfb, 0xf8, 0xf0)
WHITE = RGBColor(0xff, 0xff, 0xff)
LIGHT_BG = RGBColor(0xf5, 0xf8, 0xfb)
DARK_TEXT = RGBColor(0x10, 0x21, 0x3a)
GRAY_TEXT = RGBColor(0x4a, 0x58, 0x68)

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)

W = prs.slide_width
H = prs.slide_height

def set_rtl(text_frame):
    for para in text_frame.paragraphs:
        pPr = para._pPr if para._pPr is not None else para.get_or_add_pPr()
        rtl = parse_xml(f'<a:rtl {nsdecls("a")} val="1"/>')
        pPr.append(rtl)

def add_bg(slide, color):
    bg = slide.background
    fill = bg.fill
    fill.solid()
    fill.fore_color.rgb = color

def add_rect(slide, left, top, width, height, color, gradient_to=None):
    shape = slide.shapes.add_shape(
        1, left, top, width, height  # MSO_SHAPE.RECTANGLE = 1
    )
    shape.fill.solid()
    shape.fill.fore_color.rgb = color
    shape.line.fill.background()
    return shape

def add_gradient_rect(slide, left, top, width, height, color1, color2):
    shape = slide.shapes.add_shape(1, left, top, width, height)
    shape.line.fill.background()
    # Apply gradient via XML
    sp = shape.fill._xPr
    # Remove existing fill
    for child in sp.findall(qn('a:solidFill')):
        sp.remove(child)
    grad = parse_xml(
        f'<a:gradFill {nsdecls("a")} rotWithShape="1">'
        f'<a:gsLst>'
        f'<a:gs pos="0"><a:srgbClr val="{color1}"/></a:gs>'
        f'<a:gs pos="100000"><a:srgbClr val="{color2}"/></a:gs>'
        f'</a:gsLst>'
        f'<a:lin ang="2700000" scaled="1"/>'
        f'</a:gradFill>'
    )
    sp.append(grad)
    return shape

def add_textbox(slide, left, top, width, height, text, font_size=18,
                color=DARK_TEXT, bold=False, alignment=PP_ALIGN.RIGHT,
                font_name='Arial', rtl=True):
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = True
    p = tf.paragraphs[0]
    p.alignment = alignment
    run = p.add_run()
    run.text = text
    run.font.size = Pt(font_size)
    run.font.color.rgb = color
    run.font.bold = bold
    run.font.name = font_name
    if rtl:
        set_rtl(tf)
    return txBox

def add_multiline(slide, left, top, width, height, lines, font_size=16,
                  color=DARK_TEXT, bold=False, alignment=PP_ALIGN.RIGHT,
                  space_after=8, bullet=False):
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = True
    for i, line in enumerate(lines):
        if i == 0:
            p = tf.paragraphs[0]
        else:
            p = tf.add_paragraph()
        p.alignment = alignment
        p.space_after = Pt(space_after)
        text = line
        if bullet:
            text = '•  ' + line
        run = p.add_run()
        run.text = text
        run.font.size = Pt(font_size)
        run.font.color.rgb = color
        run.font.bold = bold
        run.font.name = 'Arial'
    if True:
        set_rtl(tf)
    return txBox

def add_gold_bar(slide, left, top, width, height=Pt(3)):
    shape = add_rect(slide, left, top, width, height, GOLD)

def create_slide_bg(slide, accent=True):
    add_bg(slide, LIGHT_BG)
    # Top accent bar
    add_rect(slide, Inches(0), Inches(0), W, Inches(0.06), NAVY)
    add_rect(slide, Inches(0), Inches(0.06), W, Inches(0.03), GOLD)
    # Footer
    add_rect(slide, Inches(0), H - Inches(0.35), W, Inches(0.35), NAVY)
    add_textbox(slide, Inches(0.3), H - Inches(0.34), Inches(6), Inches(0.3),
                'مُبْتَكِر MOBTAKIR — فضاء الشباب للتعلم والممارسة والإبداع',
                font_size=10, color=GOLD_LIGHT, alignment=PP_ALIGN.RIGHT)

def add_slide_number(slide, num):
    add_textbox(slide, W - Inches(1), H - Inches(0.34), Inches(0.8), Inches(0.3),
                str(num), font_size=10, color=WHITE, alignment=PP_ALIGN.LEFT, rtl=False)

def add_title(slide, title_text, subtitle_text=None):
    add_textbox(slide, Inches(0.6), Inches(0.3), Inches(12), Inches(0.8),
                title_text, font_size=32, color=NAVY, bold=True)
    add_gold_bar(slide, Inches(0.6), Inches(1.05), Inches(3))
    if subtitle_text:
        add_textbox(slide, Inches(0.6), Inches(1.15), Inches(12), Inches(0.5),
                    subtitle_text, font_size=15, color=GRAY_TEXT)

# ── Slide 1: Cover ─────────────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])  # blank
add_gradient_rect(slide, Inches(0), Inches(0), W, H, '0b2545', '008080')

# Logo placeholder
logo_path = os.path.join(os.path.dirname(__file__), '..', 'public', 'mb.png')
if os.path.exists(logo_path):
    slide.shapes.add_picture(logo_path, Inches(5.67), Inches(1.2), Inches(2), Inches(2))

add_textbox(slide, Inches(1), Inches(3.4), Inches(11.33), Inches(1),
            'مُبْتَكِر MOBTAKIR', font_size=44, color=WHITE, bold=True,
            alignment=PP_ALIGN.CENTER)
add_textbox(slide, Inches(1), Inches(4.4), Inches(11.33), Inches(0.6),
            'فضاء الشباب للتعلم والممارسة والإبداع', font_size=22,
            color=GOLD_LIGHT, alignment=PP_ALIGN.CENTER)
add_textbox(slide, Inches(1), Inches(5.2), Inches(11.33), Inches(0.5),
            'ديوان مؤسسات الشباب — ولاية ميلة', font_size=16,
            color=RGBColor(0xbd, 0xec, 0xe0), alignment=PP_ALIGN.CENTER)
# Gold bar
add_rect(slide, Inches(4.67), Inches(5.9), Inches(4), Pt(3), GOLD)
add_textbox(slide, Inches(1), Inches(6.1), Inches(11.33), Inches(0.5),
            'فكرة اليوم، مهارة الغد، ومستقبل نصنعه معاً.', font_size=14,
            color=RGBColor(0xd6, 0xff, 0xf1), alignment=PP_ALIGN.CENTER)

# ── Slide 2: Introduction ──────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'ما هو مُبْتَكِر؟', 'منصة تعليمية تفاعلية موجَّهة للشباب')
add_multiline(slide, Inches(0.8), Inches(2), Inches(11.5), Inches(4.5), [
    'منصة تعليمية تفاعلية تتيح اكتساب مهارات في ثمانية مجالات متنوعة عبر مسارات',
    'منظَّمة في دروس واختبارات، مع نظام نقاط وشهادات إتمام موثقة.',
    '',
    'منصة ويب + تطبيق أندرويد (مُعدّ تقنياً)',
    '8 مسارات تعليمية — 171 درساً — 27 اختباراً',
    'محتوى كامل باللغة العربية',
    'متصل بقاعدة بيانات سحابية آمنة',
], font_size=18, color=DARK_TEXT, bullet=False, space_after=10)
add_slide_number(slide, 2)

# ── Slide 3: Problem ───────────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'لماذا مُبْتَكِر؟', 'المشكلة والحاجة')
add_multiline(slide, Inches(0.8), Inches(2.2), Inches(11.5), Inches(4), [
    'غياب فضاء رقمي موحَّد وموجَّه للشباب يجمع التعلم والممارسة.',
    'نقص في المحتوى التعليمي التأسيسي باللغة العربية.',
    'حاجة المؤسسات الشبابية إلى أدوات تتبع تقدم المتعلمين.',
    'ضرورة توثيق الإنجاز بشهادات قابلة للتحقق.',
], font_size=20, color=DARK_TEXT, bullet=True, space_after=14)
add_slide_number(slide, 3)

# ── Slide 4: Vision & Goals ────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'رؤيتنا وأهدافنا')
add_textbox(slide, Inches(0.8), Inches(1.8), Inches(11.5), Inches(0.8),
            'الرؤية (مقترحة): تمكين الشباب من اكتساب مهارات القرن الحادي والعشرين عبر فضاء رقمي آمن.',
            font_size=17, color=NAVY, bold=True)
add_textbox(slide, Inches(0.8), Inches(2.6), Inches(11.5), Inches(0.5),
            'الأهداف:', font_size=17, color=NAVY, bold=True)
add_multiline(slide, Inches(0.8), Inches(3.1), Inches(11.5), Inches(4), [
    'تقديم 8 مسارات تأسيسية في مجالات متنوعة',
    'متابعة التقدم درساً بدرس',
    'قياس التحصيل عبر اختبارات تفاعلية',
    'تحفيز التعلم بنظام نقاط وإنجازات',
    'إصدار شهادات موثقة برمز QR',
], font_size=17, color=DARK_TEXT, bullet=True, space_after=10)
add_slide_number(slide, 4)

# ── Slide 5: Target Audience ───────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'لمن موجَّه مُبْتَكِر؟', 'الفئة المستهدفة')
add_multiline(slide, Inches(0.8), Inches(2.2), Inches(11.5), Inches(4), [
    'الشباب في ولاية ميلة',
    'جميع المسارات بمستوى «مبتدئ» — لا تتطلب معرفة مسبقة',
    '29 مستخدماً مسجَّلاً حتى تاريخ التقرير',
    'مناسب للمركبات الثقافية والشبابية والجمعيات',
], font_size=20, color=DARK_TEXT, bullet=True, space_after=14)
add_slide_number(slide, 5)

# ── Slide 6: Value Proposition ─────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'ماذا يقدّم مُبْتَكِر؟', 'الحل والقيمة المضافة')
add_multiline(slide, Inches(0.8), Inches(2), Inches(11.5), Inches(5), [
    'محتوى تعليمي كامل بالعربية (171 درساً في 8 مسارات)',
    'اختبارات تفاعلية مع تصحيح فوري ومراجعة',
    'نظام نقاط يمنع التكرار ويضمن العدالة',
    'شهادات PDF احترافية بتصميم ذهبي/كحلي و QR code',
    'ملف شخصي مع صورة وإحصائيات',
    'لوحة إدارة محتوى مدمجة',
    'تصميم متجاوب (هاتف + حاسوب)',
], font_size=18, color=DARK_TEXT, bullet=True, space_after=9)
add_slide_number(slide, 6)

# ── Slide 7: Platform Features ─────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'منصة الويب — 14 واجهة وظيفية')
add_multiline(slide, Inches(0.8), Inches(2), Inches(5.5), Inches(5), [
    'تسجيل الدخول وإنشاء الحساب',
    'استعادة كلمة المرور',
    'الصفحة الرئيسية + النقاط',
    'تصفح المسارات والبحث',
    'عرض الدروس الكاملة',
    'الاختبارات التفاعلية',
    'الملف الشخصي والصورة',
], font_size=16, color=DARK_TEXT, bullet=True, space_after=8)
add_multiline(slide, Inches(7), Inches(2), Inches(5.5), Inches(5), [
    'المشاريع (إنشاء وحفظ)',
    'الشهادات (إصدار + PDF)',
    'لوحة الإدارة (مسؤول/محرر)',
    'تتبع التقدم لكل درس',
    'نسبة إكمال لكل مسار',
    'تصميم متجاوب RTL',
    'دعم كامل للعربية',
], font_size=16, color=DARK_TEXT, bullet=True, space_after=8)
add_slide_number(slide, 7)

# ── Slide 8: Mobile App ────────────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'تطبيق أندرويد')
add_multiline(slide, Inches(0.8), Inches(2), Inches(11.5), Inches(4.5), [
    'تطبيق ويب مغلف عبر Capacitor',
    'معرّف: dz.mila.mobtakir — الإصدار 1.0',
    'يحمّل نفس واجهة المنصة بالكامل',
    'يتصل بنفس قاعدة البيانات',
    'أيقونة وشاشة بداية مخصصتان',
], font_size=18, color=DARK_TEXT, bullet=True, space_after=10)
# Status box
add_rect(slide, Inches(0.8), Inches(5.5), Inches(11.5), Inches(0.8), NAVY)
add_textbox(slide, Inches(1), Inches(5.55), Inches(11), Inches(0.7),
            'الحالة: مُعدّ تقنياً، غير مُختبَر على جهاز، لا توجد نسخة APK/AAB جاهزة، غير منشور.',
            font_size=16, color=GOLD_LIGHT, bold=True)
add_slide_number(slide, 8)

# ── Slide 9: Learning Tracks ───────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, '8 مسارات — 57 وحدة — 171 درساً')

# Table
table_shape = slide.shapes.add_table(9, 3, Inches(0.8), Inches(1.8), Inches(11.5), Inches(4.5))
table = table_shape.table

# Headers
headers = ['المسار', 'الدروس', 'الاختبارات']
for i, h in enumerate(headers):
    cell = table.cell(0, i)
    cell.text = h
    for p in cell.text_frame.paragraphs:
        p.alignment = PP_ALIGN.CENTER
        for run in p.runs:
            run.font.size = Pt(14)
            run.font.bold = True
            run.font.color.rgb = WHITE
            run.font.name = 'Arial'
    cell.fill.solid()
    cell.fill.fore_color.rgb = NAVY

tracks = [
    ['البرمجة وتطوير التطبيقات', '21', '6'],
    ['الذكاء الاصطناعي والتقنيات الحديثة', '21', '3'],
    ['الحساب الذهني والسوروبان', '21', '3'],
    ['الحرف الإبداعية والفنون', '21', '3'],
    ['ريادة الأعمال وتحويل الأفكار', '24', '3'],
    ['الإعلام والثقافة والإنتاج الرقمي', '21', '3'],
    ['التطوع والمبادرات المجتمعية', '21', '3'],
    ['القيادة والعمل الجماعي', '21', '3'],
]
for r_idx, row_data in enumerate(tracks):
    for c_idx, val in enumerate(row_data):
        cell = table.cell(r_idx + 1, c_idx)
        cell.text = val
        for p in cell.text_frame.paragraphs:
            p.alignment = PP_ALIGN.CENTER if c_idx > 0 else PP_ALIGN.RIGHT
            for run in p.runs:
                run.font.size = Pt(12)
                run.font.name = 'Arial'
        if r_idx % 2 == 0:
            cell.fill.solid()
            cell.fill.fore_color.rgb = RGBColor(0xf0, 0xf4, 0xf8)

add_textbox(slide, Inches(0.8), Inches(6.3), Inches(11.5), Inches(0.8),
            'إجمالي المدة: ~57 ساعة  |  91 سؤالاً  |  364 خيار إجابة  |  الإتمام = إكمال كل الدروس + اجتياز كل الاختبارات',
            font_size=13, color=NAVY, bold=True)
add_slide_number(slide, 9)

# ── Slide 10: Tech & Security ──────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'بنية تقنية حديثة وآمنة')
add_multiline(slide, Inches(0.8), Inches(2), Inches(11.5), Inches(5), [
    'الواجهة: React 18 + TypeScript 5 + Vite 5',
    'قاعدة البيانات: PostgreSQL عبر Supabase',
    'الأمان: Row Level Security على 23 جدولاً + 71 سياسة وصول',
    'المنطق الحساس: 6 إجراءات مخزنة (RPC) بتنفيذ SECURITY DEFINER',
    'الشهادات: jsPDF 4 + QR code مولَّد محلياً (Reed-Solomon)',
    'تطبيق الهاتف: Capacitor 8 (Android)',
    'الجودة: ESLint 9 + Vitest (5 اختبارات ناجحة)',
], font_size=17, color=DARK_TEXT, bullet=True, space_after=10)
add_slide_number(slide, 10)

# ── Slide 11: Current Status ───────────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
create_slide_bg(slide)
add_title(slide, 'أين نحن اليوم؟', 'حالة المشروع الحالية')

# Two columns
add_rect(slide, Inches(0.8), Inches(2), Inches(5.5), Inches(0.5), TEAL)
add_textbox(slide, Inches(0.9), Inches(2.05), Inches(5.3), Inches(0.4),
            'مكتمل', font_size=18, color=WHITE, bold=True)
add_multiline(slide, Inches(0.8), Inches(2.6), Inches(5.5), Inches(4), [
    'المنصة تعمل بالكامل (ويب)',
    '8 مسارات بمحتوى كامل منشورة',
    'المصادقة والتقدم والاختبارات',
    'إصدار الشهادات وتحميل PDF',
    'لوحة الإدارة الأساسية',
    'اختبارات برمجية ناجحة',
], font_size=15, color=DARK_TEXT, bullet=True, space_after=8)

add_rect(slide, Inches(7), Inches(2), Inches(5.5), Inches(0.5), GOLD)
add_textbox(slide, Inches(7.1), Inches(2.05), Inches(5.3), Inches(0.4),
            'قيد التطوير', font_size=18, color=WHITE, bold=True)
add_multiline(slide, Inches(7), Inches(2.6), Inches(5.5), Inches(4), [
    'تطبيق الأندرويد (مُعدّ غير مُختبَر)',
    'صفحة التحقق العام من الشهادات',
    'إدارة الأسئلة من الواجهة',
    'نظام الإشعارات',
    'عرض الإنجازات',
    'صفحة الأنشطة',
], font_size=15, color=DARK_TEXT, bullet=True, space_after=8)
add_slide_number(slide, 11)

# ── Slide 12: Future & Conclusion ──────────────────────────────
slide = prs.slides.add_slide(prs.slide_layouts[6])
add_gradient_rect(slide, Inches(0), Inches(0), W, H, '0b2545', '124b70')

add_textbox(slide, Inches(1), Inches(0.5), Inches(11.33), Inches(0.8),
            'آفاق المستقبل', font_size=36, color=WHITE, bold=True,
            alignment=PP_ALIGN.CENTER)
add_rect(slide, Inches(5.17), Inches(1.3), Inches(3), Pt(3), GOLD)

add_multiline(slide, Inches(1.5), Inches(1.8), Inches(10.33), Inches(3.5), [
    'نشر تطبيق أندرويد في Google Play',
    'صفحة تحقق عامة من الشهادات',
    'تفعيل الإشعارات والإنجازات',
    'دعم اللغة الفرنسية',
    'محتوى بمستويات متقدمة',
    'لوحة تحليلات للمسؤولين',
    'ربط المسارات بالأنشطة والمشاريع',
], font_size=18, color=GOLD_LIGHT, bullet=True, space_after=8,
   alignment=PP_ALIGN.CENTER)

add_rect(slide, Inches(2), Inches(5.3), Inches(9.33), Pt(2), GOLD)
add_textbox(slide, Inches(1), Inches(5.6), Inches(11.33), Inches(1),
            'مُبْتَكِر منصة جاهزة تخدم الشباب بمحتوى تعليمي تأسيسي آمن وموثَّق،',
            font_size=18, color=WHITE, alignment=PP_ALIGN.CENTER)
add_textbox(slide, Inches(1), Inches(6.1), Inches(11.33), Inches(1),
            'وقابلة للتوسع في مجالات وشرائح جديدة.',
            font_size=18, color=WHITE, alignment=PP_ALIGN.CENTER)
add_textbox(slide, Inches(1), Inches(6.8), Inches(11.33), Inches(0.5),
            'فكرة اليوم، مهارة الغد، ومستقبل نصنعه معاً.',
            font_size=14, color=GOLD, alignment=PP_ALIGN.CENTER, bold=True)

# Save
out_path = os.path.join(os.path.dirname(__file__), '..', 'docs', 'العرض_التقديمي_MOBTAKIR.pptx')
prs.save(out_path)
print(f'PPTX created: {out_path}')
