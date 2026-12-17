# ManMan PoB2

Công cụ cộng đồng phân tích build Path of Building Community cho PoE2 bằng tiếng Việt.

**[Tải ManMan-PoB2.exe](https://github.com/sitinhtutu6/analyze-pob/releases/latest/download/ManMan-PoB2.exe)** · [Website](https://sitinhtutu6.github.io/analyze-pob/) · [Báo cáo tương tác](https://sitinhtutu6.github.io/analyze-pob/demo.html) · [Các bản phát hành](https://github.com/sitinhtutu6/analyze-pob/releases) · [Báo lỗi](https://github.com/sitinhtutu6/analyze-pob/issues)

## Sử dụng trên Windows 10/11 x64

1. Cài .NET Framework 4.8 nếu máy còn thiếu. Mở [PoB2 Community](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2/releases) một lần để cập nhật, rồi đóng ứng dụng.
2. Lưu **ManMan-PoB2.exe** trong thư mục có quyền ghi. Đây là tệp duy nhất cần tải. Bản phát hành chưa có chữ ký Authenticode. Có thể so kết quả `Get-FileHash .\ManMan-PoB2.exe` trong PowerShell với SHA256SUMS.txt ở cùng phiên bản.
3. Mở launcher. Nếu chưa tìm được PoB2, nhấn **Chọn EXE** hoặc kéo thả file EXE của PoB2 vào launcher. Kiểm tra đường dẫn rồi bấm **Cài và mở PoB2**. Mỗi lần chơi, mở qua launcher để kích hoạt tích hợp. Nút EN/VI đổi ngôn ngữ launcher. Báo cáo và bảng F7 dùng tiếng Việt.
4. Mở build, kiểm tra Configuration và nhấn **F8**. Chọn tên kỹ năng, mở **Sát thương** và chọn **Xem nguồn theo hạng mục**.

| Phím | Chức năng |
| --- | --- |
| F7 | Xem nhanh kỹ năng chính |
| F8 | Phân tích các kỹ năng đang bật trong bộ hiện tại, truy nguồn node, trang bị, jewel, gem và buff |
| F9 | So sánh món đồ tiếng Anh đã sao chép |
| F10 | So sánh món đồ xem trước trong Items |
| Esc | Hủy phân tích |

Báo cáo có EHP, crit, DoT, AoE, Ignite, Freeze và Shock. Kịch bản toàn bộ nhóm đang bật chỉ có ý nghĩa tham khảo. So sánh item và gợi ý node ưu tiên Main Skill của PoB2 và EHP. Xem [công thức, giới hạn và cách dùng bản Lua](ManMan/HUONG-DAN.md).

## Dữ liệu và cập nhật

- Bộ tính PoB2 và trang báo cáo chạy cục bộ. Báo cáo ManMan-PoB2.html trong thư mục dữ liệu PoB2 có thể chứa thông tin riêng của build. Hãy kiểm tra trước khi chia sẻ.
- Mặc định launcher hỏi GitHub Releases về phiên bản mới khi mở. Có thể tắt trong launcher. Tải bản mới sau khi bạn xác nhận, kiểm tra SHA-256 theo metadata GitHub, giữ bản cũ cạnh EXE dưới đuôi .bak và khởi động lại. Nếu bị khóa tệp, tải thủ công. Muốn khôi phục, đóng ứng dụng, đổi tên EXE hiện tại rồi đổi đuôi bản sao cũ về tên ManMan-PoB2.exe.
- Mỗi lần bấm **Cài và mở PoB2**, launcher kiểm tra và chép lại phần tích hợp còn thiếu. Khi PoB2 tự cập nhật rồi mở lại bản gốc, hãy đóng và chạy lại bằng launcher. Thay đổi API nội bộ PoB2 có thể cần bản sửa mới.
- **Gỡ tích hợp** khi PoB2 đã đóng để xóa các tệp do công cụ quản lý. Các tệp cấu hình launcher nằm ở `%LOCALAPPDATA%\ManManPoB2`. Có thể xóa riêng launcher, cấu hình, bản sao lưu và báo cáo nếu muốn. Không xóa thư mục Builds.
- Lỗi quyền ghi thường được giải quyết bằng bản portable của PoB2 trong thư mục người dùng. Khi báo lỗi, ghi phiên bản PoB2, phiên bản ManMan và các bước tái hiện.

## Mã nguồn và phát hành

- `ManMan/` chứa Lua, báo cáo, ví dụ, bộ thử và phương án khởi động bằng CMD.
- `launcher/` chứa WinForms C# và bài kiểm tra. `docs/` là website tĩnh cho GitHub Pages.
- Chạy `python build.py` trên Windows x64 với Python 3.9+ và .NET Framework 4.8 để biên dịch và kiểm thử. Kết quả nằm ở dist. Không cần Visual Studio hoặc gói NuGet.
- Chỉnh liên kết HTTPS trong docs/settings.json. Để trống để ẩn nút. Tăng VERSION theo dạng x.y.z, cập nhật RELEASE.md rồi chạy workflow **Publish ManMan** trên main hoặc đẩy tag vX.Y.Z trùng VERSION. Workflow tự dùng địa chỉ repo đang chạy. Nếu fork, thay các URL trong README.md, docs/index.html và giá trị mặc định trong build.py trước khi phát hành.

ManMan là dự án cộng đồng độc lập. Gói không chứa bộ cài PoB2 hay dữ liệu trò chơi. Tham khảo [mã nguồn PoB2](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2).
