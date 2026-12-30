# capcut-xuat-nen

Skill cho Claude Code trên **Windows**: tạo, sửa dự án CapCut bằng [capcut-cli](https://github.com/renezander030/capcut-cli) và xuất video từ CapCut ở chế độ nền, không chiếm chuột và bàn phím.

Mỗi bản CapCut có vị trí nút khác nhau, nên Claude trên máy bạn sẽ tự viết script xuất cho máy đó một lần. Những lần sau chỉ cần gọi lại script.

## Cài đặt

Dán câu này vào Claude Code:

```
Tải repo https://github.com/trungbqvn91/capcut-xuat-nen về thư mục
.claude\skills\capcut-xuat-nen trong thư mục người dùng của tôi.
Đọc SKILL.md rồi làm phần "Thiết lập" cho máy này. Cần tôi thao tác gì
trong CapCut thì hỏi. Thử trên dự án nháp, không đụng dự án thật.
```

Sau khi thiết lập xong, mở phiên Claude Code mới và nói: *"xuất dự án CapCut tên A và B"*.

## Cần có

- Windows, CapCut bản máy tính, Claude Code
- Node.js 18 trở lên, ffmpeg (có `ffprobe`)

## Tình trạng

- `mau-capcut-5.9.ps1` là **bản mẫu**, đo trên CapCut 5.9, màn hình 125%, giao diện tiếng Việt. Từng bước đã chạy được riêng lẻ, nhưng cả script chưa chạy trọn vòng.
- Chưa thử trên CapCut đời khác. capcut-cli ghi hỗ trợ CapCut 6.x đến 9.x.
- Lưu và đóng CapCut trước khi chạy. Nên sao lưu dự án quan trọng.

Đây không phải sản phẩm của CapCut hay capcut-cli.
