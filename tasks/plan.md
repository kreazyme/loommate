# Kế hoạch triển khai UI mobile Loommate

Mốc bàn giao đầu tiên là một nhóm có thể ghi khoản chi, xem ai cần trả ai, rồi lên lịch cho hoạt động tiếp theo. Hai tình huống dùng để nghiệm thu là nhóm bạn đi du lịch và nhóm ở chung. Cả hai dùng chung luồng tạo nhóm.

Ứng dụng Flutter trong `loommate/` hiện mở màn hình đếm số mẫu. Dùng [prototype HTML](../loommate-draft.html) làm chuẩn cho luồng và nội dung tiếng Việt, [quy chuẩn giao diện](../docs/design-guideline.md) và [bộ thành phần](../docs/components.html) làm chuẩn hiển thị. Giả định cho kế hoạch này là nghiệm thu tương tác bằng dữ liệu mẫu trên iOS và Android trước khi nối dịch vụ thật.

## Thứ tự triển khai và tiêu chí bàn giao

| Đợt | Phần việc | Kiểm tra trước khi chuyển đợt |
| --- | --- | --- |
| 1. Vào ứng dụng | Thay màn hình mẫu bằng splash, kiểm tra phiên, đăng nhập, đăng ký, quên mật khẩu và xác nhận gửi yêu cầu. Tạo điều hướng chính gồm Nhóm, Cá nhân, Thông báo, Cài đặt. Dựng khung trang, hàng danh sách, trường nhập, nút, thanh chọn tab và hộp xác nhận từ bộ thành phần. | Người mới đi từ splash qua đăng nhập đến danh sách nhóm. Người có phiên vào thẳng danh sách. Lỗi nhập liệu hiển thị tại trường và giữ dữ liệu đã nhập. |
| 2. Tạo và quản lý nhóm | Danh sách đang hoạt động và đã lưu trữ, tạo nhóm, trang nhóm, sửa nhóm, thêm thành viên, cho rời và thêm lại. Màn tạo chỉ hỏi tên và tiền tệ. Màn sửa hỗ trợ loại nhóm như prototype. Bỏ trường thời gian theo dõi. Thêm chia sẻ lời mời QR, quét, xem tên nhóm rồi xác nhận tham gia. | Tạo nhóm, thêm hai thành viên và mở đúng nhóm qua QR. Khóa nhóm chuyển các màn nghiệp vụ sang chỉ đọc. Lưu trữ đưa nhóm sang danh sách đã lưu trữ. Khôi phục đưa nhóm về danh sách hoạt động. Thành viên rời nhóm vẫn có lịch sử. |
| 3. Chia tiền | Mở mặc định **Giao dịch**, kế tiếp **Công nợ**, rồi **Tổng quan**. Triển khai danh sách có bộ lọc, chi tiết, thêm, sửa, xóa cho chi phí, khoản thu và trả nợ. Với chi phí, chọn đúng một người trả và những người chịu phí. Hỗ trợ chia đều, theo tỷ trọng, số tiền cụ thể, theo từng món. Chỉ nhận ngày hôm nay hoặc trước đó. Giao dịch dùng tiền tệ của nhóm và ghi một lần. | Lưu rồi sửa một khoản chi phải cập nhật lịch sử, số dư từng người và đề xuất trả nợ. Xóa cần xác nhận. Khi đổi tiền tệ nhóm đã có giao dịch, yêu cầu tỷ giá và kiểm tra số tiền ở cả ba tab. |
| 4. Lịch trình nhóm | Danh sách và bản đồ cùng mở chi tiết một hoạt động. Lịch tháng, tuần, ngày dùng chung ngày đang xem. Thêm, sửa, xóa hoạt động, chọn địa điểm, giờ, lịch lặp và nhắc hẹn. | Chạm một ngày trên lịch, mở hoạt động, sửa giờ rồi trở về đúng ngày. Hoạt động có địa điểm xuất hiện trên bản đồ, hoạt động thiếu địa điểm vẫn mở được từ danh sách. |
| 5. Checklist, ví và cá nhân | Giao việc cho thành viên, đặt hạn, đánh dấu hoàn tất, sửa và xóa. Ở mục Cá nhân, tổng hợp lịch và việc từ các nhóm. Trong ví nhóm, cho phép lưu mã phòng hoặc nhập thủ công, quét QR bằng camera hoặc chọn ảnh, xem lại kết quả trước khi lưu. | Đánh dấu việc đã xong từ màn cá nhân và kiểm tra lại checklist nhóm. Quét QR của ví, đặt tên, lưu rồi mở lại mã. QR mời nhóm phải dẫn đến bước xác nhận tham gia qua luồng mời. |
| 6. Thông báo và cài đặt | Danh sách thông báo, trạng thái đã đọc, đánh dấu tất cả, mở nội dung liên quan. Hồ sơ, tùy chọn thông báo theo loại, điều khoản và chính sách, đăng xuất có xác nhận. | Nhắc lịch mở đúng hoạt động trong đúng nhóm. Nếu nội dung đã xóa, người dùng có đường quay lại. Sửa hồ sơ, lưu tùy chọn và đăng xuất về màn đăng nhập. |

Đợt 2 cung cấp nhóm, thành viên và trạng thái chỉnh sửa cho toàn bộ màn nghiệp vụ. Sau đợt 2 có thể triển khai chia tiền và lịch trình song song. Ví dùng lại bộ quét QR của luồng tham gia nhóm. Hoàn thiện màn Cá nhân sau khi có dữ liệu lịch và checklist, rồi nối điểm đến của thông báo khi các màn chi tiết đã sẵn sàng.

## Nghiệm thu hai luồng ưu tiên

**Chia tiền.** An trả 300.000 ₫ cho bữa ăn của An, Bình và Chi. Sau khi chia đều, An được nhận 200.000 ₫, Bình và Chi mỗi người cần trả 100.000 ₫. Từ Công nợ, ghi Bình trả An 100.000 ₫. Số dư của Bình về 0, tổng chi của nhóm vẫn là 300.000 ₫. Trong **Tổng quan**, đổi giữa toàn kỳ và từng tháng, kiểm tra ba biểu đồ của cả nhóm gồm chi theo danh mục, chi theo ngày và số tiền từng thành viên đã trả. Mỗi biểu đồ cần có đơn vị, giá trị đọc được và trạng thái khi kỳ được chọn chưa phát sinh chi phí.

**Lịch trình.** Tạo hoạt động ăn tối, chọn ngày, giờ, địa điểm và nhắc trước giờ hẹn. Tìm lại cùng hoạt động qua danh sách, bản đồ, lịch tuần và màn Cá nhân. Đổi giờ ở màn chi tiết, kiểm tra các chế độ xem cùng hiển thị giờ mới. Với hoạt động lặp, hộp xác nhận xóa phải nói rõ phạm vi trước khi người dùng quyết định.

## Tổ chức và kiểm tra trên thiết bị

- Bắt đầu từ `app/lib/main.dart`. Đặt điều hướng trong `lib/application.dart`, theme và thành phần dùng chung trong `lib/common/`. Mỗi màn hình có thư mục `lib/pages/<screen>/` chứa file page, file provider và thư mục `widgets/`. Danh sách, chi tiết và biểu đồ đọc chung dữ liệu nhóm. Dùng cùng phép tính cho số dư và biểu đồ để kết quả khớp sau mỗi lần lưu.
- Mỗi danh sách cần trạng thái đang tải, trống và lỗi có thể thử lại. Biểu mẫu giữ dữ liệu khi lưu lỗi và chặn bấm lưu hai lần. Kiểm tra quay lại sau khi chỉnh sửa, bàn phím che nút lưu, tên nhóm dài, số tiền lớn và cỡ chữ trợ năng. Nhãn “cần trả” và “được nhận” phải đọc được cả khi người dùng khó phân biệt màu.
- Trong `loommate/`, chạy `fvm flutter analyze` và `fvm flutter test` từng đợt. Thay bài kiểm tra bộ đếm mẫu bằng kiểm tra luồng mở app. Dùng widget test cho biểu mẫu, tab, trạng thái chỉ đọc và hai kịch bản nghiệm thu trên.
- Trên iOS và Android, kiểm tra camera được cấp hoặc bị từ chối quyền, ảnh thiếu QR, QR mời hết hiệu lực và thao tác quay lại từ bộ quét. Nghiệm thu UI bằng nhắc hẹn mẫu trước. Khi nối dịch vụ, kiểm tra riêng việc nhận thông báo thật và mở đúng hoạt động khi app đang đóng.
