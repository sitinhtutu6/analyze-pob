# ManMan VN 1.2.0 cho Path of Building 2 Community

Công cụ bổ trợ độc lập cho Windows, dùng bộ tính, dữ liệu gem và cây của PoB2 trên máy. Không cần API key, Python hoặc cài thêm Lua. Các tệp Lua, HTML và CMD trong gói là mã nguồn có thể chỉnh sửa.

## Dùng launcher 1.2.0

Cách đơn giản nhất là tải ManMan-PoB2.exe theo [hướng dẫn chính](../README.md). Đóng PoB2 trước khi đổi phiên bản, mở EXE mới và nhấn Cài và mở PoB2. Bản EXE có sẵn các tệp cần thiết và hỗ trợ cài lại trên bản 1.0.x hoặc 1.1.0 có dấu cài đặt. Các bước CMD bên dưới dành cho người muốn chạy trực tiếp từ mã nguồn.

## Cập nhật bản Lua chạy bằng CMD

Đóng PoB2, giải nén toàn bộ bản 1.2.0 rồi kéo EXE PoB2 vào Start-ManMan.cmd của bản mới. Có thể giải nén đè lên thư mục ManMan cũ nếu bạn muốn giữ shortcut. Nếu giải nén riêng, sửa shortcut để trỏ tới CMD mới. Chạy lại CMD cũ có thể chép phiên bản lỗi trở lại.

Nhấn F7 trong build và kiểm tra tiêu đề có số 1.2.0. Các nút dùng nhãn chữ tiếng Việt dựng sẵn trong năm tệp f7-*.png, không cần cài thêm font. Khi thiếu nhãn, menu có thể hiển thị chữ không dấu dự phòng. Cửa sổ dưới 624 đơn vị chiều rộng xếp nút theo chiều dọc. Tên skill có ký tự ngoài ASCII được giản lược riêng trong bảng F7. Báo cáo HTML giữ nguyên tiếng Việt.

## Bắt đầu

1. Mở PoB2 Community bản gốc một lần, hoàn tất cập nhật rồi đóng ứng dụng. Nếu chưa có, lấy từ [trang phát hành chính thức](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2/releases).
2. Giải nén toàn bộ ZIP vào thư mục riêng có quyền ghi. Kéo file **Path of Building-PoE2.exe** hoặc thư mục PoB2 lên **Start-ManMan.cmd**. Cũng có thể chạy CMD trực tiếp khi đã cài PoB2 ở vị trí mặc định, hoặc đặt thư mục ManMan ngay trong thư mục PoB2. Nếu có nhiều bản, hãy kéo đúng bản muốn dùng.
3. Mở build. Chọn Main Skill, phần của kỹ năng và bộ vũ khí. Kiểm tra Configuration, cấp địch, boss, trạng thái gây ra và điều kiện có thể duy trì. Nhấn F7.
4. Tiếp tục mở PoB2 qua CMD để có menu ManMan. Với các lần sau có thể tạo shortcut Windows tới CMD và thêm đường dẫn EXE trong dấu nháy kép làm đối số. Nếu mở thẳng PoB2 bản gốc, menu sẽ không xuất hiện.

| Phím | Tác dụng trong cửa sổ PoB2 |
| --- | --- |
| F7 | Mở bảng nhanh cho kỹ năng chính và ba nút phân tích. Hãy đóng hộp thoại PoB đang mở trước. |
| F8 | Quét các kỹ năng đang bật trong bộ hiện tại và tạo báo cáo cho build đang mở, kể cả thay đổi chưa lưu. |
| F9 | Copy nguyên item tiếng Anh có dòng Rarity từ game, trade hoặc file mẫu, rồi nhấn F9 ở PoB2. Chỉ dùng nội dung clipboard khi gọi chức năng này. |
| F10 | Thử item đang chọn trong khung xem trước của tab Items. |
| Esc | Hủy phân tích đang chạy. |

Báo cáo mở trong trình duyệt mặc định. Nếu trình duyệt chặn mở file, tìm **ManMan-PoB2.html** trong thư mục dữ liệu người dùng PoB2. Bản portable thường ghi cạnh Launch.lua. Mỗi lần phân tích ghi lại file này. Lưu bản sao với tên riêng nếu muốn giữ lịch sử. Trang cũ cần tải lại nếu trình duyệt dùng lại tab. Khi đổi build giữa lúc tính, báo cáo bị hủy để tránh trộn dữ liệu.

## Xem nguồn sát thương của từng kỹ năng

1. Nhấn **F8**. Trong **Tổng quan**, bấm tên kỹ năng để xem trang **Sát thương**. Có thể đổi kỹ năng ngay trong báo cáo ở các trang Sát thương, Chí mạng và DoT, AoE & trạng thái.
2. Bấm **Xem nguồn theo hạng mục**. Lọc theo Node, Item, Jewel hoặc gõ tên. Bảng ghi tên node và ID, tên món và vị trí trang bị, hoặc tên jewel và ID ô trên cây. Xem giá trị cùng dòng mod gốc khi PoB cung cấp đủ thông tin. Nguồn từ gem, vũ khí, buff hoặc cấu hình cũng có thể xuất hiện.
3. Đối chiếu theo hạng mục và hệ sát thương. Ví dụ trong bản mẫu, chọn Fireball và lọc INC để tìm Projectile Damage #56651, Sun Loop và Solar Shard ở ô #60735. Một mod có thể tác động lên nhiều hệ hoặc kỹ năng. Không cộng lặp các dòng giữa các bảng. Giá trị mod cũng không phải phần trăm DPS tăng khi tháo hoặc mặc đồ.
4. Vào **DoT, AoE & trạng thái** để tìm kỹ năng tạo hiệu ứng, rồi chọn kỹ năng để xem chi tiết. AoE cho biết phạm vi. Freeze thể hiện tích lũy đóng băng và Shock là hiệu ứng tăng sát thương nhận vào. Không cộng các giá trị đó vào DPS.
5. So sánh Full DPS theo nhóm bạn đã đánh dấu trong PoB với **Giả lập tất cả nhóm đang bật**. Cả hai dùng quy tắc tổng hợp của PoB. Kịch bản giả lập không đổi các dấu chọn trên build. Thời gian thi triển, tài nguyên, chuyển vũ khí và khả năng duy trì hiệu ứng có thể khiến kết quả thực chiến thấp hơn.

ManMan đọc các kỹ năng chủ động mà PoB tạo trong bộ hiện tại, kể cả hai kỹ năng cùng nhóm. Gem hỗ trợ đi cùng kỹ năng được hỗ trợ. Nhóm tắt không được đưa vào giả lập. Nếu PoB không tính được một kỹ năng, xem cảnh báo và đối chiếu trực tiếp trong Calcs. Để thử phần khác của một kỹ năng nhiều phần hoặc bộ kỹ năng khác, chọn lại trong PoB và nhấn F8.

## Thử ngay với build mẫu

Mở ../docs/demo.html để xem báo cáo mẫu ngoại tuyến. Để chạy lại, chép Example/Fireball-ManMan.xml vào thư mục Builds của PoB2 khi ứng dụng đã đóng, sau đó mở build qua ManMan. Dùng Ctrl+A và Ctrl+C trong Example/Phoenix-Eye.txt rồi nhấn F9 trong PoB2. Đây là bộ dữ liệu minh họa có Custom Modifiers, node đã cấp điểm, jewel và đồ giả lập. Có 7 kỹ năng đang bật, trong đó Spark và Frostbolt cùng nhóm. Arc đã tắt. Ở kịch bản tất cả nhóm đang bật, tổng DoT xấp xỉ 59,14 DPS gồm 40,61 từ Flame Wall và 18,53 từ Ignite mạnh nhất của Firestorm.

| Thử Phoenix Eye trên PoB2 0.26.0 | Combined DPS | EHP |
| --- | ---: | ---: |
| Đang dùng | 481,33 | 4.768,84 |
| Thay Sun Loop ở Ring 1 | 512,16 (+6,40%) | 4.828,54 (+1,25%) |
| Thay Moon Coil ở Ring 2 | 583,84 (+21,30%) | 3.890,31 (−18,42%) |

Ring 1 tăng cả hai chỉ số. Ring 2 cho DPS cao hơn nhưng mất kháng lạnh và sét. Khi thử item thật, đối chiếu yêu cầu thuộc tính, slot, chất lượng, rune, skill cấp từ vũ khí và trạng thái mục tiêu.

## Đọc báo cáo

- **Tổng quan** đưa ra thiên hướng (dọn quái, đánh boss, tốc độ, chống chịu, kết liễu) kèm tiêu chí. Đây là nhận định từ dấu hiệu. Muốn so hai bối cảnh, đặt mục tiêu thường và boss trong Configuration, tạo hai báo cáo độc lập. Loại buff chỉ có khi hạ quái nếu boss không sinh thêm quái.
- **Sát thương, Chí mạng** hiển thị kết quả cho kỹ năng bạn đang xem trong báo cáo. Chọn đúng skill và chế độ tương đương khi đối chiếu Calcs. BASE là giá trị cơ bản hoặc cộng thẳng theo đơn vị chỉ số. INC gom tăng và giảm. MORE là hệ số nhân. LOCAL là chỉ số tại món đồ. OVERRIDE đặt lại giá trị. FLAG bật một cơ chế. Mod có thể hợp lệ theo cờ kỹ năng nhưng nhánh đó không có sát thương gốc. Đọc bảng từng hệ và từng tay để kiểm tra.
- **Chống chịu** cho biết EHP, giới hạn một hit, các nguồn cộng chỉ số và tác động của việc bỏ từng món giáp hoặc trang sức. PoB thay đổi EHP theo sát thương định sẵn của kẻ địch. Hãy kiểm tra cả ngưỡng chịu hit và DoT.
- **DoT, AoE & trạng thái** tách Ignite, Poison, Bleed, vùng cháy, Freeze và Shock theo dữ liệu PoB trả về. “Arena” ở đây được hiểu là sát thương duy trì trong vùng. Thanh thời gian chỉ ước lượng sát thương tuyến tính, không mô phỏng chuyển động boss hoặc cơ chế chồng vùng.
- **Combo kỹ năng** suy luận trình tự theo tên và thẻ. Thử từng nhóm phụ đang bật trong bộ hiện tại bằng cách tạm dùng bản sao nhóm đã tắt trong lúc gọi bộ tính, rồi phục hồi tham chiếu trước khi trả điều khiển. Chênh lệch cho biết ảnh hưởng lên skill chính. Không tự xác nhận được thao tác, khả năng đánh trúng, thời gian duy trì hoặc các cờ người dùng đặt thủ công.
- **So trang bị**, thử mod và gợi ý node vẫn đánh giá sát thương theo Main Skill ở PoB và EHP của nhân vật. Chọn lại Main Skill ở PoB trước khi thử nâng cấp cho kỹ năng khác. So trang bị gọi chính bộ tính thay đồ của PoB cho từng slot phù hợp. Dấu gạch ngang biểu thị dữ liệu không có hoặc không thể tính tỉ lệ. Nếu một mod bị PoB bỏ qua hoặc mất nguồn cấp skill, cần kiểm tra lại trong Items.
- **Gợi ý nâng cấp** thử tối đa 180 đường ở khoảng cách 1–3 điểm trên cây thường, kể cả điểm đi qua. Loại nhánh Ascendancy và nhánh riêng của bộ vũ khí. Kiểm tra điều kiện, điểm còn lại, node chọn thuộc tính và chi phí đổi đường. Điểm cân bằng lấy trung bình phần trăm tăng sát thương chính và EHP, rồi chia số điểm cần dùng. Có thể đổi ưu tiên ở đầu trang.
- **Thử mod** dùng 34 dòng mẫu trên bản sao Ring 1, so với cùng bản sao chưa thêm dòng. Chỉ xếp hạng các mẫu có lợi theo mục tiêu. Đây là phép thử tác động lên build. PoB có thể không hiểu mod mới, hoặc mod đó chỉ xuất hiện trên loại đồ khác. Chọn dòng tiếng Anh để tra Trade rồi xác nhận item cụ thể bằng F9. Không tự tìm giá hoặc mua bán.
- **Dịch trang bị** dùng từ điển ngoại tuyến. Cụm lạ được giữ nguyên hoặc đánh dấu dịch một phần. Một số tiêu đề từ bảng Calcs giữ nguyên tiếng Anh để đối chiếu. Luôn xem lại diễn giải điều kiện và dòng gốc.
- Với minion, trang sát thương ưu tiên đầu ra của đệ tử chính khi có, phần phòng thủ thuộc nhân vật. Full DPS phụ thuộc các nhóm đã chọn trong PoB. Không cộng lặp với Combined DPS.

## Cập nhật, riêng tư và gỡ bỏ

CMD đặt ManManVN.lua cùng thư mục ManManVN cạnh Launch.lua, sau đó truyền script riêng cho launcher. Không sửa Launch.lua, manifest, tệp dữ liệu hoặc EXE gốc. Trên bản source, script nằm trong src và EXE ở runtime. CMD chỉ tự cập nhật tệp của tool đã có dấu installed-by-manman.txt. Nếu không có quyền ghi, dùng PoB2 portable trong thư mục riêng.

PoB2 tự cập nhật như bình thường. Nếu trình cập nhật mở lại cửa sổ gốc thì đóng và mở lại qua CMD. Không khóa phiên bản. Khi PoB đổi giao diện nội bộ, cách nạp Lua hay ý nghĩa trường dữ liệu, có thể cần sửa adapter. Nếu một mục lỗi, đọc cảnh báo ở Tổng quan và đối chiếu với Calcs.

Báo cáo chứa tên build, kỹ năng, item, mod, các chỉ số và một số lựa chọn Configuration. ManMan không gửi dữ liệu ra mạng. PoB2 vẫn có các chức năng mạng riêng. Chỉ chia sẻ bản báo cáo sau khi xem lại nội dung.

Để gỡ, đóng PoB, xóa ManManVN.lua và thư mục ManManVN do tool tạo, xóa báo cáo nếu muốn, rồi dùng EXE chính thức. Không xóa Launch.lua hay thư mục Builds.

## Thông tin kỹ thuật

- [Mã nguồn PoB2](https://github.com/PathOfBuildingCommunity/PathOfBuilding-PoE2) và [launcher](https://github.com/PathOfBuildingCommunity/PathOfBuilding-Launcher) được tham chiếu. Gói không chứa bộ cài, dữ liệu game hay mã nguồn PoB2.
- Các điểm tích hợp gồm launch.OnFrame, launch.OnKeyDown, calcsTab.mainEnv, calcs.initEnv, calcs.perform, calcs.calcFullDPS, GetMiscCalculator, ModStore.Tabulate, ItemsTab.IsItemValidForSlot và node.path. Tool chia phép thử qua nhiều khung hình, không chạy lại phân tích trên mọi khung hình.
- Bài kiểm thử trong tests/check.lua chạy từ src của source PoB2 với LuaJIT, lua-utf8, thư viện runtime/lua và hai thành phần ManManVN đã đặt cạnh Launch.lua. Dùng bản source riêng cho kiểm thử. Xem tests/RESULTS.md.
