# Loommate · Quy chuẩn giao diện

Dùng bộ token này cho mọi màn hình Loommate, từ danh sách nhóm, giao dịch và công nợ đến lịch, biểu mẫu và hộp thoại. Giao diện sáng, nền pha màu nhẹ, bề mặt trắng, chữ màu mực và một màu tím chủ đạo cho hành động chính. Số tiền và tên đối tượng có độ nổi bật cao nhất trong từng khối.

## 1. Màu và nền

| Token | Giá trị | Cách dùng |
| --- | --- | --- |
| `--page-fill` | Nền `#F3F8F7`, hồng `#F1E4E2` ở góc trên trái, tím nhạt `#B4BDF6` ở góc dưới phải | Phủ một lần trên nền màn hình. Các section dùng chung lớp nền này. |
| `--glass` | `rgba(255,255,255,.69)` | Card nhóm, hàng giao dịch, thẻ lịch đặt trực tiếp trên nền trang. |
| `--surface-solid` | `#FFFFFF` | Input, menu, dialog, bottom sheet và mặt của segment đang chọn. Dùng nền đặc cho các lớp có nội dung bên dưới. |
| `--surface-muted` | `#E8E6E4` | Rãnh segmented control, nền bộ lọc đang chọn, vùng phụ. |
| `--ink` / `--muted` | `#171719` / `#595053` | Tên, số tiền, nội dung chính / thời gian, mô tả, đơn vị. |
| `--accent` | `#7151BF` | Nút chính với chữ trắng; liên kết và điểm nhấn trên nền sáng. |
| `--gain` / `--loss` | `#21815A` / `#B34248` | Khoản được nhận / cần trả. Kèm dấu hoặc nhãn rõ nghĩa. Màu đỏ cũng dùng cho lỗi nhập liệu. |
| `--line` | `rgba(39,32,71,.10)` | Viền nhẹ 1 px cho chip, card có viền và nút phụ. |
| `--focus` | `#432F85` | Vòng focus bàn phím, dày 2 px, cách mép 2 px. |

Công thức nền trong CSS, xếp lớp từ trên xuống:

```css
--page-fill:
  radial-gradient(ellipse at 90% 100%, #b4bdf6, transparent 40%),
  radial-gradient(ellipse at 8% 0%, #f1e4e2, transparent 45%),
  #f3f8f7;
```

Dành gradient bão hòa cho thẻ tóm tắt đặc biệt, ví dụ thẻ thu dùng tím `#A47AF8 → #8258DF`, thẻ chi dùng xanh `#60B9FC → #437BD7`, cùng góc 135°. Đặt nhãn trên vùng đủ tương phản; với chữ nhỏ, ưu tiên nền đặc khi cần. Phông tím đậm bao quanh hai điện thoại trong bản preview chỉ dùng khi trình bày mockup.

## 2. Layout, padding và khoảng cách

Đơn vị bên dưới là CSS px ở mức zoom mặc định. Tiêu đề màn hình, mép card và nút cuối trang cùng bám một lề ngang. Với một card chứa danh sách, áp dụng padding ở hàng để nội dung chỉ thụt vào một lần.

| Token | Giá trị | Vị trí áp dụng |
| --- | ---: | --- |
| `--page-inset` | 18 px | Lề trái/phải của nội dung trên điện thoại; cộng safe area cho cạnh có tai thỏ hoặc thanh hệ thống. |
| `--section-gap` | 24 px | Từ đáy section trước đến tiêu đề section sau. |
| `--heading-gap` | 12 px | Từ tiêu đề đến card, danh sách hoặc trường đầu tiên. |
| `--card-pad` | 16 px | Padding bốn cạnh của card độc lập và nội dung sheet. |
| `--row-pad` | 12 px | Padding bốn cạnh của hàng danh sách; inset ngang của ô nhập. |
| `--group-gap` | 8 px | Giữa icon và chữ, hai nút cạnh nhau, nhãn và ô nhập. |
| `--row-gap` | 4 px | Khe giữa hai hàng có nền riêng, khoảng cách nhãn với mô tả phụ. |

Trên điện thoại, ưu tiên một cột. Đặt tên hoặc mô tả trong cột co giãn, số tiền canh phải và giữ trên một dòng. Cho phép hàng tăng chiều cao khi chữ lớn. Khi hai nút có nhãn dài, xếp dọc và dùng hết chiều rộng. Với màn hình rộng, giới hạn cột biểu mẫu ở 560 px và căn giữa; danh sách và phần chi tiết có thể đặt cạnh nhau nếu mỗi cột còn ít nhất 320 px.

## 3. Hình dạng, viền và bóng

| Token | Giá trị | Áp dụng |
| --- | --- | --- |
| `--control-radius` | 8 px | Nút chữ, input, select, textarea. |
| `--card-radius` | 12 px | Card, hàng có nền riêng, popover. |
| Radius của lớp phủ | 20 px | Bốn góc dialog; hai góc trên của bottom sheet. |
| `--pill-radius` | 999 px | Chip lọc và segment; dùng 50% cho avatar hoặc nút icon vuông. |
| `--shadow-selected` | `0 1px 5px #0002` | Làm nổi segment đang chọn trên rãnh xám. |
| Bóng lớp phủ | `0 8px 24px rgba(8,8,26,.14)` | Menu và dialog nổi; scrim phía sau dialog dùng `rgba(8,8,26,.32)`. |

Card thông thường có bề mặt sáng, không đổ bóng. Nếu nhiều hàng nằm chung trong một card, dùng đường phân cách 1 px thay cho khe giữa các hàng. Khung bo 26 px trong demo mô phỏng mép thiết bị.

## 4. Chữ, số và icon

Ưu tiên Inter, sau đó đến font hệ thống. Dùng sentence case và nhãn hành động cụ thể như “Ghi giao dịch”, “Thêm lịch”, “Ghi nhận đã trả”.

| Vai trò | Cỡ / chiều cao dòng | Độ đậm |
| --- | --- | --- |
| Tổng tiền nổi bật | 32 / 38 px | 620 |
| Giá trị trên card | 22 / 28 px | 600 |
| Tiêu đề màn hình, section | 17 / 24 px | 550 |
| Nội dung, tên đối tượng | 14 / 20 px | 400 cho nội dung, 550 cho tên |
| Nhãn nút, bộ lọc | 12 / 16 px | 500 |
| Ngày, mã, chú thích | 11 / 16 px | 400 |

Dùng chữ số có độ rộng cố định (`tabular-nums`) ở cột tiền và số thay đổi động. Dùng định dạng tiền theo locale của ứng dụng, ví dụ **250.000 ₫** trong tiếng Việt. Icon thao tác 16–20 px, nét khoảng 1,5 px; avatar danh sách 28 px. Vùng chạm của điều khiển trên điện thoại tối thiểu 44 × 44 px, có thể rộng hơn hình icon.

## 5. Áp dụng vào component

| Component | Quy cách |
| --- | --- |
| Nút | Cao tối thiểu 44 px; padding ngang 16 px; radius 8 px. Mỗi cụm hành động có một nút tím chính. Nút phụ dùng nền sáng, chữ mực và viền mảnh. |
| Segmented control / chip | Segment dùng rãnh xám với inset 3 px; mục chọn có nền trắng và bóng nhẹ. Chip lọc có viền 1 px, cách nhau 8 px, xuống hàng khi thiếu chỗ. |
| Hàng giao dịch / thành viên | Icon hoặc avatar bên trái, tên và mô tả xếp dọc, giá trị hoặc trạng thái bên phải. Dùng chung row padding, radius và màu chữ giữa các danh sách. |
| Trường nhập | Nhãn nằm trên input, cách 8 px; input cao tối thiểu 44 px, nền trắng, radius 8 px. Lỗi có viền đỏ và lời giải thích dưới trường; giữ nguyên dữ liệu đã nhập. |
| Dialog / bottom sheet | Tiêu đề ở đầu, nội dung cách 12 px, hàng hành động cách nội dung 24 px. Sheet chừa safe area dưới nút cuối. |
| Biểu đồ | Lưới ngang nhạt, đường xu hướng mảnh 1,5–2 px. Với biểu đồ kiểu mẫu, chuyển nét từ `#5063AD` sang `#C77E80`, đánh dấu điểm cuối bằng vòng tròn rỗng. |

**Trạng thái tương tác.** Khi nhấn, làm tối nhẹ nền nút; khi điều hướng bằng bàn phím, hiện vòng focus. Nút bị vô hiệu hóa dùng nền xám, chữ phụ và thuộc tính disabled. Bộ lọc cho biết lựa chọn bằng cả bề mặt lẫn trạng thái ngữ nghĩa, ví dụ `aria-pressed`. Khi danh sách trống, dùng một câu mô tả ngắn và hành động phù hợp, ví dụ “Chưa có giao dịch” và “Ghi giao dịch”.

**Ví dụ trong Loommate.** “Nhóm của bạn” dùng card cho từng nhóm; “Công nợ” dùng hàng danh sách với tên thành viên và số tiền có nhãn; “Ghi giao dịch” dùng cột biểu mẫu và một nút chính ở cuối. Cả ba màn hình giữ cùng nền, lề trang, tiêu đề và khoảng cách section.

## Nguồn và bản mẫu

Ảnh tham chiếu cung cấp bố cục sáng, sắc tím, hàng danh sách mờ và cách phân cấp số tiền. Palette Dribbble công bố cho toàn ảnh gồm `#08081A`, `#E3E5EB`, `#1C115D`, `#2F179E`, `#3D30E8`, `#A9B4E7`, `#7F7DC1`, `#595053`. Giá trị token, font, kích thước, biểu mẫu và trạng thái tương tác ở trên là quyết định triển khai cho Loommate. [Thiết kế của Mohammad Saju](https://dribbble.com/shots/26774507-Expense-Tracker-App-Investment)

Bản HTML minh họa nền trang, card, danh sách, nút, chip và biểu đồ bằng hai màn hình tài chính của shot. Có thể đổi loại số dư và kỳ biểu đồ để xem trạng thái được chọn. [Mở bản mẫu component](./components.html)
