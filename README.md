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
| F6 | Phân tích sâu, Build Doctor, so boss, thử gem, đo đóng góp và lập kế hoạch passive |
| F7 | Xem nhanh kỹ năng chính |
| F8 | Phân tích các kỹ năng đang bật trong bộ hiện tại, truy nguồn node, trang bị, jewel, gem và buff |
| F9 | So tối đa 10 món tiếng Anh hoặc thử cả bộ. Xem [ví dụ](ManMan/Example/Two-Rings.txt) |
| F10 | So sánh món đồ xem trước trong Items |
| Esc | Hủy phân tích |

Báo cáo có EHP, crit, DoT, AoE, Ignite, Freeze và Shock. Kịch bản toàn bộ nhóm đang bật chỉ có ý nghĩa tham khảo. So sánh item và gợi ý node ưu tiên Main Skill của PoB2 và EHP. Xem [công thức, giới hạn và cách dùng bản Lua](ManMan/HUONG-DAN.md).

## Phân tích sâu

## ManMan PoB2 2.0.0

**F8** dùng hằng ngày. **F6** chạy phân tích sâu có thể mất nhiều thời gian. Nhấn Esc để hủy. Hãy giữ nguyên build khi chờ. F7 vẫn mở menu nhanh cũ.

| Mục | Cách đọc |
| --- | --- |
| Build Doctor | Chọn một trong 9 mục tiêu. Kiểm tra mana, kháng, thuộc tính, Spirit, support và ngưỡng chịu đòn. Các mốc ban đầu lấy theo chính build, hãy nhập mốc bạn muốn đạt. |
| Đóng góp & mục tiêu | F6 thử từng nguồn trên kỹ năng chính. So quái thường, Boss và Pinnacle bằng cách đổi enemyIsBoss trên bản sao. Cấu hình nhập tay có thể ghi đè mặc định. |
| Mô phỏng combo | Chọn kỹ năng, thêm hoặc xóa bước, nhập số giây thi triển, tỉ lệ tiếp xúc, thời gian nghỉ, hồi mana và máu địch. Tùy chọn Ignite giữ nguồn mạnh nhất theo thời lượng PoB. |
| Kế hoạch & Trade | F6 thử tối đa 360 đường trong 10 điểm và ghép kế hoạch 5/10/20 điểm. Tính lại mỗi lần ghép để tránh cộng trùng điểm. Chọn mod để sao chép và tìm thủ công trên Trade. |
| So trang bị | F9 đọc clipboard, F10 đọc item xem trước. Xem từng kỹ năng trong bộ vũ khí liên quan và cảnh báo thay đổi kháng, thuộc tính, Spirit. |
| Lịch sử & xuất file | Lưu tối đa 30 mốc cục bộ, nhập/xuất JSON, tải bản HTML đầy đủ hoặc hướng dẫn TXT. Nếu trình duyệt chặn lưu hoặc đường dẫn file thay đổi, dùng JSON để chuyển mốc. HTML và JSON có thể chứa dữ liệu riêng của build. |

### Thử nhiều món

Sao chép nguyên nội dung ManMan/Example/Two-Rings.txt rồi nhấn F9 trong PoB2. Mỗi món bắt đầu bằng Rarity và ngăn cách bởi một dòng chỉ có ba dấu bằng. Tối đa 10 món trong 64 KiB. Để thử đồng thời, thêm một dòng tên ô như @Ring 1 ngay trước Rarity của từng món. Dùng tên ô đúng như PoB, mỗi ô một lần. Chế độ cả bộ không hỗ trợ ô jewel, ô phụ thuộc và bộ vũ khí không hoạt động. Xác nhận lại giới hạn đồ unique, hai tay và kỹ năng cấp từ trang bị.

### Giới hạn của phép tính

- Nguồn, mục tiêu, trang bị, gem và passive dùng bộ tính PoB2. Khi tháo một node giữa đường, phép thử chỉ đo tác động chỉ số. Không tự hoàn điểm hoặc sửa cây. Chưa tối ưu đường riêng từng bộ vũ khí hoặc Ascendancy.
- Kế hoạch gộp tối đa 50 đường đứng đầu mỗi mục tiêu. Không đảm bảo tối ưu toàn cây. Support được lọc theo tương thích với Main Skill rồi thử thay support đang bật đầu tiên hoặc thêm một nếu nhóm chưa có support. Phải kiểm tra socket, giới hạn gem, chi phí và điều kiện sử dụng thực tế. Các nhóm kỹ năng do vật phẩm cấp có thể thiếu phép thử gem.
- So từng ô trang bị cho tất cả kỹ năng liên quan. Đánh giá cả bộ, xếp hạng node, gem, mod và so mục tiêu dựa trên Main Skill và phòng thủ nhân vật.
- Mô phỏng theo bước 0,1 giây, dùng DPS đã tính theo cấu hình hiện tại. Nhập thời gian nghỉ cho cooldown và nạp đạn. Chưa tự dựng chuỗi trigger, thời gian boss di chuyển, nhiều đạn chồng trúng, các DoT khác kéo dài sau bước, các trạng thái thay đổi theo từng hit hoặc đánh đồng thời bằng đệ tử. Không cộng thêm Shock, Freeze hoặc AoE như nguồn DPS.
- Thời gian cạn mana dùng hồi tự nhiên. Kiểm tra chuỗi hit phòng thủ dựa trên tỉ lệ tuyến tính đối với Maximum Hit Taken. Không thay thế mô phỏng từng đòn với giáp, né, block, sát thương hỗn hợp và hồi phục.
- Phiên bản PoB2 khác có thể thay đổi giao diện Lua. Nếu thiếu số liệu, xem cảnh báo rồi đối chiếu tab Calcs. Báo cáo xử lý ở máy người dùng, không yêu cầu VPS.

## Nếu EXE không hiện cửa sổ

Kiểm tra %LOCALAPPDATA%\ManManPoB2\startup.log. Nếu không có log, kiểm tra .NET Framework 4.8 và thông báo Windows về tệp tải xuống. Có thể chạy ManMan/Start-ManMan.cmd bằng cách kéo EXE PoB2 vào để sử dụng bộ phân tích trong khi chẩn đoán launcher.

## Dữ liệu và cập nhật

- Bộ tính PoB2 và trang báo cáo chạy cục bộ. Báo cáo ManMan-PoB2.html trong thư mục dữ liệu PoB2 có thể chứa thông tin riêng của build. Hãy kiểm tra trước khi chia sẻ.
- Mặc định launcher hỏi GitHub Releases về phiên bản mới khi mở. Có thể tắt trong launcher. Tải bản mới sau khi bạn xác nhận, kiểm tra SHA-256 theo metadata GitHub, giữ bản cũ cạnh EXE dưới đuôi .bak và khởi động lại. Nếu bị khóa tệp, tải thủ công. Muốn khôi phục, đóng ứng dụng, đổi tên EXE hiện tại rồi đổi đuôi bản sao cũ về tên ManMan-PoB2.exe.
- Mỗi lần bấm **Cài và mở PoB2**, launcher kiểm tra và chép lại phần tích hợp còn thiếu. Khi PoB2 tự cập nhật rồi mở lại bản gốc, hãy đóng và chạy lại bằng launcher. Thay đổi API nội bộ PoB2 có thể cần bản sửa mới.
- **Gỡ tích hợp** khi PoB2 đã đóng để xóa các tệp do công cụ quản lý. Các tệp cấu hình launcher nằm ở `%LOCALAPPDATA%\ManManPoB2`. Có thể xóa riêng launcher, cấu hình, bản sao lưu và báo cáo nếu muốn. Không xóa thư mục Builds.
- Lỗi quyền ghi thường được giải quyết bằng bản portable của PoB2 trong thư mục người dùng. Khi báo lỗi, ghi phiên bản PoB2, phiên bản ManMan và các bước tái hiện.

## Mã nguồn và phát hành

- `ManMan/` chứa Lua, báo cáo, ví dụ, bộ thử và phương án khởi động bằng CMD.
- `launcher/` chứa WinForms C# và bài kiểm tra. `docs/` là website tĩnh cho GitHub Pages.
- Chạy `python build.py` trên Windows x64 với Python 3.9+ và .NET Framework 4.8 để biên dịch và kiểm thử. Kết quả nằm ở dist. Không cần Visual Studio hoặc gói NuGet. Build Windows cần .NET Framework 4.8 Developer Pack (người dùng cuối chỉ cần runtime).
- Chỉnh liên kết HTTPS trong docs/settings.json. Để trống để ẩn nút. Tăng VERSION theo dạng x.y.z, cập nhật RELEASE.md rồi chạy workflow **Publish ManMan** trên main hoặc đẩy tag vX.Y.Z trùng VERSION. Workflow tự dùng địa chỉ repo đang chạy. Nếu fork, thay các URL trong README.md, docs/index.html và giá trị mặc định trong build.py trước khi phát hành.

ManMan là dự án cộng đồng độc lập. Gói không chứa bộ cài PoB2 hay dữ liệu trò chơi. Tham khảo [mã nguồn PoB2](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2).
