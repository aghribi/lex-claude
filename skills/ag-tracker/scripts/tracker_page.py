"""Standalone page of a tracker source (an Artifact body: title, style,
content, no html/head/body tags) for a static host such as GitLab
Pages: adds the document skeleton the Artifact viewer supplies and
drops the private parts (rows <tr class="private">, spans
<span class="private">, which hold no nested span).

    python tracker_page.py <source.html> <out/index.html>
"""
import pathlib
import re
import sys

src = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
src = re.sub(r"^<!--.*?-->\s*", "", src, flags=re.S)  # artifact URL note
src = re.sub(r'<tr class="private">.*?</tr>\s*', "", src, flags=re.S)
src = re.sub(r'<span class="private">.*?</span>', "", src, flags=re.S)
head, sep, body = src.partition("</style>")
page = (
    "<!doctype html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n"
    "<meta name=\"viewport\" content=\"width=device-width, "
    "initial-scale=1, viewport-fit=cover\">\n"
    "<style>body{margin:0}img{max-width:100%}[hidden]{display:none!important}"
    "</style>\n"
    f"{head}{sep}\n</head>\n<body>\n{body.strip()}\n</body>\n</html>\n")
out = pathlib.Path(sys.argv[2])
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(page, encoding="utf-8")
print(out)
