---
name: capcut-xuat-nen
description: Dựng, sửa dự án CapCut bằng capcut-cli và tự xuất video từ CapCut trên Windows ở chế độ nền (không chiếm chuột, bàn phím). Đọc khi người dùng muốn tạo/sửa dự án CapCut hoặc nói "xuất dự án CapCut". Lần đầu trên mỗi máy phải làm phần "Thiết lập" để viết script xuất cho đúng bản CapCut của máy đó.
---

# CapCut: dựng bằng capcut-cli, xuất nền bằng script riêng của máy

Hai việc tách nhau:
- **Tạo, sửa dự án:** lệnh `capcut` (capcut-cli), làm trên file, lúc CapCut ĐÃ ĐÓNG.
- **Xuất video:** script `xuat.ps1` trong thư mục này. Chưa có file đó thì làm phần Thiết lập. Có rồi thì chỉ gọi nó, KHÔNG viết lại, KHÔNG chụp ảnh khi nó báo thành công.

## Thiết lập (một lần cho mỗi máy)

1. Ghi lại phiên bản CapCut (thư mục con của `%LOCALAPPDATA%\CapCut\Apps`), độ phóng màn hình, ngôn ngữ CapCut. Cần Node 18+ và ffmpeg/ffprobe.
2. `npm install -g capcut-cli@0.39.4`, xem lệnh bằng `capcut describe --compact`. Tài liệu của họ ghi hỗ trợ CapCut 6.x đến 9.x; bản khác thì báo người dùng trước.
3. Nhờ người dùng tự tạo trong CapCut một dự án nhỏ (2 clip, 1 dòng chữ), lưu, đóng CapCut. capcut-cli lấy dự án này làm mẫu.
4. Tạo một dự án THỬ. Nhờ người dùng mở, sửa một chỗ, lưu, đóng, mở lại. Còn nguyên thì mới tin phần ghi.
5. Viết `xuat.ps1` từ `mau-capcut-5.9.ps1`. File mẫu đo trên CapCut 5.9, màn hình 125%, giao diện tiếng Việt. Từng bước đã chạy được riêng lẻ, nhưng cả script CHƯA chạy trọn vòng lần nào: coi là bản nháp. Những chỗ phải đo lại:
   - điều kiện phiên bản `^5\.9\.`;
   - tên và lớp cửa sổ: màn hình chính (`HomePage*`), hộp xuất (`Xuất` hoặc `Export`), các hộp thoại lúc mở;
   - `$MeasuredDpi` và bốn vị trí trong `$Pos`;
   - cách đọc độ dài dự án. CapCut 9.x có thể giữ timeline chính trong `Timelines\<id>\`;
   - dự án vừa sửa gần nhất có đứng đầu danh sách không, và CapCut có tạo file `.locked` trong thư mục dự án đang mở không.
   Cách đo: mở CapCut, liệt kê cửa sổ, chụp từng cửa sổ bằng hàm `Shot` có sẵn trong mẫu, xem ảnh, tính khoảng cách từ nút tới MÉP cửa sổ.
6. Chạy trên dự án thử 3 lần liên tiếp, đều ra file đúng độ dài mới coi là xong. Ghi phiên bản CapCut và ngày đo vào cuối file này.

## Bẫy đã gặp thật (trên CapCut 5.9)

- **Gửi phím tắt không chạy nền được:** Ctrl+E chỉ chắc ăn khi CapCut ở trước mặt. Vì vậy dùng cú bấm gửi thẳng tới cửa sổ (`PostMessage`), không dùng `SendKeys`.
- **Không chạy `capcut export` trên Windows:** nó mở file JSON bằng ứng dụng mặc định rồi gửi Ctrl+E vào cửa sổ đang ở trước mặt.
- **Phải rê chuột trước khi bấm:** gửi vài `WM_MOUSEMOVE` rồi mới nhấn, thả. Bấm thẳng thì nút trên thanh tiêu đề không nhận.
- **Không tìm được nút theo tên:** CapCut tự vẽ giao diện, UI Automation chỉ thấy khung cửa sổ. Bộ đọc chữ có sẵn của Windows bỏ sót đúng nút Xuất. Tên CỬA SỔ thì đọc được: dùng nó để biết đang ở bước nào.
- **Chụp cửa sổ bị che:** `PrintWindow` với cờ 2. Cửa sổ thu xuống taskbar thì đừng trông vào; đẩy nó xuống dưới cùng thay vì thu nhỏ.
- **Một cửa sổ đen đúng vị trí khung xem trước** là vùng phát video, không phải quảng cáo.
- **Hộp thoại lúc mở** (kiểm tra máy, mời cập nhật, bật thông báo): đóng bằng `WM_CLOSE`. Quảng cáo có thể hiện muộn vài giây.
- **Danh sách dự án là hình vẽ:** không biết dòng nào tên gì, nên phải xác nhận đúng dự án trước khi bấm Xuất.
- **CapCut ghi đè danh sách dự án khi thoát:** chỉ sửa `root_meta_info.json` lúc CapCut đã đóng hẳn, và lưu bản sao trước.
- **PowerShell 5.1:** file `.ps1` có chữ tiếng Việt phải lưu UTF-8 có BOM.

## Quy tắc

- CapCut đang mở sẵn thì dừng và nhờ người dùng lưu, đóng. Không tự tắt CapCut của họ.
- Không bao giờ bấm cập nhật CapCut, mua Pro hay Chia sẻ. Gặp hộp lạ thì dừng, chụp lại, hỏi.
- Chỉ báo "đã xuất" khi file có thật và `ffprobe` cho độ dài khớp dự án.
- Sửa dự án có sẵn thì làm trên bản sao. `capcut diff` không thấy phóng to, đổi vị trí, đổi đoạn nguồn: đừng dựa vào nó để kết luận "không có gì đổi".

## Đã đo trên máy này

(Claude điền sau khi thiết lập: phiên bản CapCut, độ phóng, ngôn ngữ, ngày, kết quả 3 lần chạy.)
