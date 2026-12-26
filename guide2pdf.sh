#!/bin/sh
# guide2pdf.sh
#   builds "docs/7800basic Guide.html" and "docs/7800basic Guide.pdf" from
#   docs/7800basic_guide.md, the master copy of the guide, styled by
#   docs/7800basic_guide.css. Needs pandoc and weasyprint.

cd "$(dirname "$0")/docs" || exit 1

for TOOL in pandoc weasyprint ; do
  if ! which $TOOL >/dev/null 2>&1 ; then
    echo "### ERROR: $TOOL is needed to build the guide. Exiting."
    exit 1
  fi
done

pandoc 7800basic_guide.md -f gfm -t html5 --standalone --self-contained \
  --css 7800basic_guide.css --metadata pagetitle="7800basic Guide" \
  -o "7800basic Guide.html" || exit 1
weasyprint --presentational-hints "7800basic Guide.html" "7800basic Guide.pdf" || exit 1
echo "built docs/7800basic Guide.html and docs/7800basic Guide.pdf"
