# Kiểm tra ManMan VN 1.1.0

Đã chạy cùng bộ kiểm thử LuaJIT qua HeadlessWrapper của PoB2 trên hai bản. Bản 0.25.0 dùng tag v0.25.0. Bản 0.26.0 dùng commit 01b8050f86f9bb5ec4680b0e27106b343ed95b48 trên dev.

| Ca thử | 0.25.0 | 0.26.0 |
| --- | --- | --- |
| Fireball, Ignite, nguồn từ Gold Ring và tắt Elemental Weakness | Đạt | Đạt |
| Frostbolt, tích lũy Freeze và ngưỡng Poise | Đạt | Đạt |
| Spark và Shock | Đạt | Đạt |
| Skeletal Sniper, đầu ra đệ tử | Đạt | Đạt |
| Lightning Arrow, nguồn tay chính | Đạt | Đạt |
| So hai ô nhẫn, thử mod và chi phí đường node | Đạt | Đạt |
| XML trước và sau phân tích ở 5 ca đơn và 1 ca nhiều kỹ năng | Đạt | Đạt |
| Tách Spark và Frostbolt cùng nhóm, bỏ nhóm Arc đã tắt | Đạt | Đạt |
| Đối chiếu 5 kỹ năng với kết quả khi đổi Main Skill | Đạt | Đạt |
| Truy nguồn node #56651, Test Ring ở Ring 1 và Solar Shard ở ô #60735 | Đạt | Đạt |
| So sánh DoT của kịch bản toàn bộ nhóm bật và Full DPS đã chọn | Đạt | Đạt |
| Phát hiện và tính Spark tại nhóm thứ 25 | Đạt | Đạt |
| Menu F7 và báo cáo F8/F9/F10 qua callback | Đạt | Đạt |

Các chỉ số đối chiếu gồm CombinedDPS, TotalDotDPS, IgniteDPS, ShockChanceOnHit, FreezeBuildupAvg và AreaOfEffectRadiusMetres. Các kỹ năng được thử gồm Spark, Frostbolt, Flame Wall, Elemental Weakness và Skeletal Sniper Minion. Bài thử chấp nhận giá trị bằng nhau, cùng thiếu hoặc lệch dưới 0,000001. Môi trường headless báo thiếu hình Sapphire, nhưng vẫn đọc đúng dòng mod và ID ô jewel.

Kiểm tra riêng F7 trên hai phiên bản ở kích thước 831 × 514, 480 × 400 và 1920 × 1080. Bài kiểm thử chặn các lệnh vẽ của SimpleGraphic, kiểm tra số nhãn hình, ký tự văn bản, giới hạn và giao nhau của bốn nút. Cả ba nút báo cáo đều tạo được file khi gọi Click. Chạy thêm với biến môi trường MM_NO_LABELS=yes trên 0.26.0 để kiểm tra chế độ dự phòng.

Đã nạp lại XML Fireball mẫu vào 0.26.0 và kiểm tra kết quả khớp báo cáo. Đã mở 9 mục báo cáo mẫu trên Chromium ở chiều rộng 1380 và 390 px, thử lọc, dịch mod, thay ưu tiên, khoảng cách node và thời gian trong vùng. Đã chọn lần lượt 7 kỹ năng ở 3 trang chi tiết, thử bộ lọc Node, Item, Jewel và kiểm tra danh sách nguồn INC. Không có lỗi JavaScript trong lượt kiểm tra.

Phần đồ họa và clipboard của PoB được thay bằng hàm mô phỏng trong môi trường headless. Chưa chạy trình khởi động CMD, cửa sổ đồ họa hoặc thao tác mở trình duyệt mặc định trên Windows thật. Các bài thử này không xác nhận toàn bộ skill, trang bị đặc biệt hoặc bản PoB tương lai.
