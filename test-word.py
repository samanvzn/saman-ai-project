python3 -c "
import docx
doc = docx.Document()
doc.add_paragraph('سلام از هوش مصنوعی سامان')
doc.save('test-word.docx')
"