"""Build genai_report.pdf next to this script.

usage: python make_report.py   (needs: pip install reportlab, and the DejaVu fonts in D below)
"""
from pathlib import Path
from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.lib.units import mm
from reportlab.lib.styles import ParagraphStyle as S
from reportlab.platypus import *
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
D="/usr/share/fonts/truetype/dejavu/"
for n,f in (("B","DejaVuSans.ttf"),("BB","DejaVuSans-Bold.ttf"),("M","DejaVuSansMono.ttf")): pdfmetrics.registerFont(TTFont(n,D+f))
pdfmetrics.registerFontFamily("B",normal="B",bold="BB",italic="B",boldItalic="BB")
ink=colors.HexColor("#1f2933"); acc=colors.HexColor("#1d5c63"); red=colors.HexColor("#b42318"); lt=colors.HexColor("#eef4f4"); ln=colors.HexColor("#c9d5d6")
b=S("b",fontName="B",fontSize=9.3,leading=13.6,textColor=ink,spaceAfter=5)
t=S("t",parent=b,fontName="BB",fontSize=19,leading=24,textColor=acc,spaceAfter=2)
sub=S("sub",parent=b,textColor=colors.HexColor("#52606d"),spaceAfter=8)
h=S("h",parent=b,fontName="BB",fontSize=12.5,leading=16,textColor=acc,spaceBefore=9,spaceAfter=4,keepWithNext=1)
c=S("c",parent=b,fontSize=8.4,leading=11.4,spaceAfter=0)
ch=S("ch",parent=c,fontName="BB",textColor=colors.white)
q=S("q",parent=b,fontSize=8.8,leading=12.6,leftIndent=8,rightIndent=8,backColor=lt,borderPadding=6,spaceBefore=5,spaceAfter=11)
code=S("code",parent=q,fontName="M",fontSize=8.4)
cap=S("cap",parent=b,fontSize=8.6,leading=12,fontName="BB",spaceBefore=8,spaceAfter=3,keepWithNext=1)
note=S("note",parent=b,fontSize=8,leading=11,textColor=colors.HexColor("#52606d"),spaceBefore=3)
def P(x,s=b): return Paragraph(x,s)
def L(items,num=False):
    return ListFlowable([ListItem(P(i,S("li",parent=b,spaceAfter=3)),leftIndent=14) for i in items],bulletType="1" if num else "bullet",bulletFontName="B",bulletFontSize=9 if num else 7,leftIndent=14,spaceAfter=4)
def T(rows,w):
    tb=Table([[P(x,ch) for x in rows[0]]]+[[P(x,c) for x in r] for r in rows[1:]],colWidths=[x*mm for x in w],repeatRows=1)
    tb.setStyle(TableStyle([("BACKGROUND",(0,0),(-1,0),acc),("ROWBACKGROUNDS",(0,1),(-1,-1),[colors.white,lt]),("LINEBELOW",(0,0),(-1,-1),.4,ln),("VALIGN",(0,0),(-1,-1),"MIDDLE"),("TOPPADDING",(0,0),(-1,-1),3.5),("BOTTOMPADDING",(0,0),(-1,-1),3.5)]))
    return tb
X='<font color="#b42318"><b>no plan</b></font>'
e=[]
e+=[P("Can an LLM write our planning problems?",t),P("Kitchen Nightmares: Planning Edition. GenAI variant. Akshata, for Christian and Simone. 22 December 2026.",sub)]
e+=[P("<b>In short.</b> We described our four kitchen problems in English and asked Claude, ChatGPT and Gemini to write the PDDL problem files. With a precise description, 10 of 12 files were exact copies of ours (apart from some names). With a natural description, 10 of 12 could be solved, but none matched our kitchen. Four files had no plan. After seeing only the planner's message, the LLMs repaired all four.",q)]
e+=[P("1. The question",h),P("When an LLM gets a planning problem wrong, is it bad at PDDL, or was our description too vague? To separate the two, we wrote every problem in two ways."),
P("<b>Precise</b> states every fact. From p01:"),P("“There is one burner, at the stove, and it is free. There are two plates, both at the pass, and both are clean.”",q),
P("<b>Natural</b> is how a head chef would say it. It always leaves out where the chefs stand, the rooms and the plates. All of p01:"),P("“Christian, Simone, tonight we have a pasta and a soup. The pasta is ready to cook, but the soup still needs prep. There's only one burner, and it's free. You're both free too, so get onto it!”",q)]
e+=[P("2. How we tested it",h),L([
"We wrote 8 descriptions: p01 to p04, each precise and natural.",
"Every LLM got the same prompt: a short instruction, our <font name='M'>domain.pddl</font>, and one description. That gives 8 prompts x 3 LLMs = 24 files.",
"Every prompt went into its own separate chat (temporary chats for ChatGPT and Gemini), so no answer could build on an earlier one.",
"We ran Fast Downward on each file to see whether a plan exists.",
"A small script, <font name='M'>compare.py</font>, listed the starting facts and goals that were missing or extra compared with Christian's file. Different names for the same place count as equal."],True)]
e+=[P("For example, this precise sentence should become two starting facts:",b),P("“There is one burner, at the stove, and it is free.”<br/><font name='M'>(burner-at burner1 stove)<br/>(burner-free burner1)</font>",q),
P("If the LLM forgets the second fact, the planner treats the burner as not free, because anything not written in the file counts as false. This is why one missing line can break a whole problem."),PageBreak(),P("3. Results",h),P("Each cell shows how many of our starting facts the file contains, then the plan length. “Exact copy” means the same objects, starting facts and goal as our file, even if some names differ. The natural files also contain facts that ours doesn't have.",b),
P("Precise descriptions",cap),T([["Problem","Our file","Claude","ChatGPT","Gemini"],
["p01","22 facts, 21 steps","22 of 22, 21 steps","22 of 22, 21 steps","22 of 22, 21 steps"],
["p02","37 facts, 33 steps","37 of 37, 33 steps","36 of 37, "+X,"37 of 37, 33 steps"],
["p03","39 facts, 47 steps","39 of 39, 47 steps","38 of 39, "+X,"39 of 39, 47 steps"],
["p04","64 facts, 105 steps","64 of 64, 105 steps","64 of 64, 105 steps","64 of 64, 105 steps"]],[22,37,37,37,37]),
P("Natural descriptions",cap),T([["Problem","Our file","Claude","ChatGPT","Gemini"],
["p01","22 facts, 21 steps","21 of 22, 20 steps","18 of 22, 24 steps","20 of 22, 20 steps"],
["p02","37 facts, 33 steps","29 of 37, 30 steps","11 of 37, "+X,"30 of 37, 32 steps"],
["p03","39 facts, 47 steps","12 of 39, 23 steps","30 of 39, 42 steps","32 of 39, 46 steps"],
["p04","64 facts, 105 steps","35 of 64, 85 steps","17 of 64, 40 steps","35 of 64, "+X]],[22,37,37,37,37]),
P("p01 to p03 use A* with the blind heuristic, so those plans are the shortest possible. p04 is too large for that, so it uses greedy search with h_FF, and its plans may not be the shortest. The very low counts (11, 12 and 17) come from files that put the whole kitchen in one room, which changes every fact about a place.",note),
P("Totals",cap),T([["LLM","Precise: exact copy","Natural: can be solved","Natural: exact copy"],["Claude","4 of 4","4 of 4","0 of 4"],["ChatGPT","2 of 4","3 of 4","0 of 4"],["Gemini","4 of 4","3 of 4","0 of 4"],["<b>Total</b>","<b>10 of 12</b>","<b>10 of 12</b>","<b>0 of 12</b>"]],[35,45,45,45])]
e+=[P("4. What went wrong",h),P("<b>A missing fact, so no plan.</b> All four failures are the same kind of mistake: at least one starting fact is missing for a dish that needs no prep. In p03, ChatGPT's list of starting facts ends like this:"),
P("(needs-prep steak)<br/><br/>;; Pasta is already ready to cook",code),
P("The last line is only a comment, and the planner ignores comments. The fact <font name='M'>(prepped pasta)</font> was never written. A dish must be prepped before it can be cooked, and <font name='M'>prep</font> only works on dishes marked <font name='M'>needs-prep</font>. So the pasta can never be cooked, and the goal can't be reached."),
P("<b>A plan, but for the wrong kitchen.</b> The natural descriptions didn't mention plates, so every LLM assumed one clean plate per dish. In our p03 and p04 there are fewer clean plates than dishes, so the chefs must wash some. In the plans for the LLMs' natural files, nobody washes anything. The planner gives no warning, because the file is valid. It is just an easier problem than ours.")]
e+=[PageBreak(),P("5. Can the LLM repair its own file?",h),P("We gave each failed file back with the domain, the description and one message from the planner: “Task is provably unsolvable.” We did not say what was wrong."),
T([["Failed file","What the LLM added","Facts matching now","Plan now"],
["ChatGPT, precise p02","(prepped pasta)","37 of 37","33 steps"],["ChatGPT, natural p02","(ingredients-at pasta kitchen)","11 of 37","17 steps"],["ChatGPT, precise p03","(prepped pasta)","39 of 39","47 steps"],["Gemini, natural p04","(prepped pasta) and (prepped omelette)","37 of 64","87 steps"]],[42,60,36,32]),
Spacer(1,5),P("All four worked on the first attempt, and no other fact was changed. The two precise files are now exact copies of ours. The two natural files can be solved, but still describe a different kitchen, because the planner's message can't reveal a wrong assumption.")]
e+=[P("6. What it means",h),L(["<b>The description mattered more than the PDDL.</b> All 24 files had valid syntax and the right goal. Most differences came from facts that our natural text left out.",
"<b>“It has a plan” is not the same as “it is right”.</b> The planner catches impossible problems. Only a comparison, or a person, catches the wrong kitchen.",
"<b>LLM plus planner is a good team.</b> The LLM writes the file, the planner finds the impossible ones, and in our four cases the LLM repaired them. A person still has to check the assumptions."])]
e+=[P("7. Limits",h),L(["Each prompt was run once per LLM. This shows what can go wrong, not how often, and it is not a ranking.",
"Claude was Claude Sonnet, run as fresh agents told to read only the prompt. ChatGPT and Gemini were used through their web apps (Gemini on the Pro plan, set to “Auto”), which didn't show the exact model.",
"We didn't measure time in a comparable way, so we can't say whether this is faster than writing the files by hand.",
"We tested problem files only. We didn't ask an LLM to write the domain."])]
e+=[KeepTogether([P("8. Use of AI",h),P("We used AI tools where needed.")])]
def foot(cv,d):
    cv.setFont("B",7.5); cv.setFillColor(colors.HexColor("#7b8794")); cv.drawString(20*mm,11*mm,"Kitchen Nightmares: Planning Edition, GenAI variant"); cv.drawRightString(190*mm,11*mm,str(d.page))
SimpleDocTemplate(str(Path(__file__).with_name("genai_report.pdf")),pagesize=A4,leftMargin=20*mm,rightMargin=20*mm,topMargin=15*mm,bottomMargin=16*mm,title="Can an LLM write our planning problems?",author="Akshata").build(e,onFirstPage=foot,onLaterPages=foot)
