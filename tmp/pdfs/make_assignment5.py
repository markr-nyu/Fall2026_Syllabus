from reportlab.lib.colors import HexColor
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import inch
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, ListFlowable, ListItem, PageBreak, KeepTogether


OUT = "output/pdf/Assignment_5_Requirements_Revised.pdf"
BLUE = HexColor("#2864F0")
TEXT = HexColor("#26333D")

doc = SimpleDocTemplate(
    OUT,
    pagesize=letter,
    rightMargin=0.82 * inch,
    leftMargin=0.82 * inch,
    topMargin=0.72 * inch,
    bottomMargin=0.65 * inch,
    title="Assignment 5 Requirements - Revised",
    author="CSCI UA.0060",
)

styles = getSampleStyleSheet()
body = ParagraphStyle("Body", parent=styles["BodyText"], fontName="Helvetica", fontSize=10.8,
                      leading=14.6, textColor=TEXT, spaceAfter=8)
heading = ParagraphStyle("Heading", parent=body, fontSize=16.5, leading=20, textColor=BLUE,
                         spaceBefore=10, spaceAfter=9)
title1 = ParagraphStyle("Title1", parent=body, alignment=TA_CENTER, fontSize=15.5,
                        leading=19, textColor=BLUE, spaceAfter=7)
title2 = ParagraphStyle("Title2", parent=title1, fontSize=17, leading=21, spaceAfter=26)
bullet = ParagraphStyle("Bullet", parent=body, leftIndent=5, firstLineIndent=0, spaceAfter=5)
question = ParagraphStyle("Question", parent=body, fontSize=10.5, leading=14, spaceAfter=8)
example = ParagraphStyle("Example", parent=body, leftIndent=18, rightIndent=10, fontSize=10.2,
                         leading=13.7, textColor=HexColor("#394854"), borderColor=HexColor("#C9D7F8"),
                         borderWidth=0.8, borderPadding=7, backColor=HexColor("#F5F8FF"), spaceAfter=9)

story = [
    Paragraph("CSCI UA.0060", title1),
    Paragraph("Assignment 5 - SQL Queries", title2),
    Paragraph("Deliverables", heading),
    Paragraph("Upload the following files to your GitHub repository for this assignment:", body),
    ListFlowable([
        ListItem(Paragraph("A single <b>.sql</b> file containing all of your queries.", bullet)),
        ListItem(Paragraph("A single <b>.txt</b> file containing (1) the output produced by each query and (2) a brief explanation, in your own words, of the SQL query logic.", bullet)),
    ], bulletType="bullet", leftIndent=22, bulletFontName="Helvetica", bulletFontSize=9, spaceAfter=7),
    Paragraph("Filename should be FirstInitialLastName-Assign5.sql. For example, John Smith's deliverables would be JSmith-Assign5.sql + JSmith-Assign5.txt.", body),
    Paragraph("Overall Requirements", heading),
    Paragraph("In this assignment, you will develop SQL queries to respond to the questions listed below concerning the United Helpers activities. In order to ensure that there are clear, \"correct\" answers, you will use a standard database, not the one you created in the last assignment.", body),
    Spacer(1, 7),
    Paragraph("The .sql file to create the database can be forked from an EdStem repository here:", body),
    Paragraph('<link href="https://edstem.org/us/courses/105050/workspaces/pcb9R92a0kcUD9yh1DJKH8EB4ta7vpi8" color="#0759D8"><u>https://edstem.org/us/courses/105050/workspaces/pcb9R92a0kcUD9yh1DJKH8EB4ta7vpi8</u></link>', body),
    Paragraph("Or, the .sql file is also available in this GitHub repository if you would prefer to work in your own development environment.", body),
    Paragraph("Copy the queries you develop into the .sql file. For each query, copy the returned output into the .txt file and immediately follow it with a brief explanation of what the query is doing. The explanation must rephrase the SQL logic in your own words; do not simply repeat the SQL statement.", body),
    Paragraph("<b>Example explanation:</b> \"This JOIN matches each volunteer to the tasks assigned to them by connecting rows with the same volunteer ID. It then displays the volunteer's name and the matching task description.\" Include the actual output from the query as well.", example),
    Paragraph("Upload both files to your GitHub repository. Upload to Brightspace the link to your GitHub repository.", body),
    Paragraph("Assignment Questions", heading),
]

questions = [
"How many containers of antibiotics are currently available?",
"Which volunteer(s), if any, have phone numbers that do not start with the number 2 and whose last name is not Jones. Query should retrieve names rather than ids.",
"Which volunteer(s) are working on transporting tasks? Query should retrieve names rather than ids.",
"Which task(s) have yet to be assigned to any volunteers (provide task descriptions, not the codes)?",
"Which type(s) of package contain some kind of bottle?",
"Which items, if any, are not in any packages? Answer should be item descriptions.",
"Which task(s) are assigned to volunteer(s) that live in New Jersey (NJ)? Answer should have the task description and not the task ids.",
"Which volunteers began their assignments in the first half of 2021? Answer should have the volunteer names and not their ids.",
"Which volunteers have been assigned to tasks that include packing spam? Answer should have the volunteer names and not their ids.",
"Which item(s) (if any) have a total value of exactly $100 in one package? Answer should be item descriptions.",
"How many volunteers are assigned to tasks with each different status? The answer should show each different status and the number of volunteers sorted from highest to lowest.",
"Which task creates the heaviest set of packages and what is the weight? Show both the taskCode and the weight (You should be able to do this without using any sub-queries).",
"How many tasks are there that do not have a type of \"packing\"?",
"Of those items that have been packed, which item (or items) were touched by fewer than 3 volunteers? Answer should be item descriptions.",
"Which packages have a total value of more than 100? Show the packageIds and their value sorted from lowest to highest.",
]

story.append(ListFlowable(
    [ListItem(Paragraph(q, question), value=i) for i, q in enumerate(questions, 1)],
    bulletType="1", start="1", leftIndent=30, bulletFontName="Helvetica", bulletFontSize=10.5,
    bulletOffsetY=0, spaceAfter=8,
))
story.extend([
    KeepTogether([Paragraph("Grading Rubric", heading), Paragraph("See Brightspace for Grading Rubric", body)])
])

doc.build(story)
print(OUT)
