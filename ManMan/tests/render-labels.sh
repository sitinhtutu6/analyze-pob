#!/bin/sh
# Optional source for the five UI labels. Run with ImageMagick 7 and Inter.
set -eu
cd "$(dirname "$0")/../ManManVN"
font=${INTER_BOLD:-$(fc-match -f '%{file}' 'Inter:weight=bold')}
label() {
  magick -size "$2" xc:none -gravity center -font "$font" -pointsize "$3" -fill "$4" -annotate +0+0 "$5" -depth 8 "PNG32:f7-$1.png"
}
label build 356x64 30 '#67ebce' 'F8   Phân tích build'
label copy 356x64 30 '#f8d9ac' 'F9   So item đã copy'
label view 356x64 29 '#aad4ff' 'F10   So item đang xem'
label close 224x52 28 '#eff5ff' 'Đóng'
label hint 760x52 28 '#c6d2e2' 'Chọn báo cáo để mở trong trình duyệt'
