---
mo-ta: Phieu mo ta case troliao-tienpc1
trang-thai: active
phien-ban: v0.1
created-at: 2026-06-08 11:20 +07:00
updated-at: 2026-06-08 11:20 +07:00
---

# Phiếu mô tả trường hợp sử dụng 01 trang

## Thông tin chung

| Mục | Nội dung |
| --- | --- |
| Tên nhóm | troliao-tienpc1 |
| Tên bài toán | Trợ lý chính sách nhân sự giả lập (HR Policy Assistant - Simulation) |
| Người dùng chính | Cán bộ nhân viên (tra cứu chính sách) và Bộ phận Nhân sự (HR L1 - duyệt phản hồi) |
| Người chịu trách nhiệm trình bày | troliao-tienpc1 |
| Phiên bản | v0.1 |

## Mô tả bài toán

Hiện nay tại đơn vị giả lập, cán bộ nhân viên gặp nhiều khó khăn khi tự tra cứu các quy định về chính sách nghỉ phép, định mức công tác phí và quy trình phê duyệt hành chính do các văn bản này dài hàng chục trang và phân tán ở nhiều nơi. Bộ phận Nhân sự (HR) cũng bị quá tải khi phải trả lời thủ công hàng loạt câu hỏi trùng lặp mỗi ngày. 

Để giải quyết vấn đề này, dự án đề xuất xây dựng một Trợ lý AI ứng dụng mô hình ngôn ngữ lớn (LLM) và kỹ thuật RAG (Retrieval-Augmented Generation) trên kho tài liệu giả lập. Trợ lý AI sẽ đọc câu hỏi của nhân viên, tìm kiếm thông tin chính xác từ kho chính sách giả lập, soạn thảo bản nháp câu trả lời kèm nguồn trích dẫn cụ thể.

## Đầu vào

| Loại đầu vào | Mô tả | Nguồn dữ liệu mô phỏng |
| --- | --- | --- |
| Tài liệu | Các quy chế nghỉ phép, quy định công tác phí giả lập dạng văn bản (.md) | Tài liệu mẫu: `synthetic-data/sample-use-cases.md` và các tệp văn bản tự tạo mô phỏng |
| Bảng dữ liệu | Bảng định mức chi tiêu công tác phí giả định | Bảng dữ liệu mô phỏng tự tạo |
| Log/ticket/email | Câu hỏi bằng ngôn ngữ tự nhiên từ nhân viên (ví dụ: "Cho tôi hỏi đi công tác tỉnh X thì được phụ cấp bao nhiêu?") | Kịch bản câu hỏi kiểm thử tự soạn của nhóm |

## Đầu ra mong muốn

| Đầu ra | Định dạng | Người sử dụng |
| --- | --- | --- |
| Câu trả lời giải đáp thắc mắc | Văn bản (Text) ngắn gọn, đúng trọng tâm chính sách | Nhân viên hỏi tra cứu |
| Nguồn trích dẫn làm căn cứ | Tên văn bản, số chương, điều, mục cụ thể (ví dụ: Điều 5, Quy chế số 999-GL) | Nhân viên và Chuyên viên HR kiểm duyệt |
| Cảnh báo / Khuyến nghị liên hệ | Thông tin liên hệ giả lập (email/hotline giả định) khi câu hỏi ngoài phạm vi | Nhân viên hỏi tra cứu |

## Giá trị kỳ vọng

- Thời gian tiết kiệm dự kiến: Nhân viên giảm thời gian tìm kiếm tài liệu từ 15 phút xuống dưới 1 phút. Bộ phận HR giảm 60% số lượng câu hỏi trùng lặp gửi trực tiếp đến HR L1.
- Lỗi hoặc thiếu sót muốn giảm: Giảm 90% các trường hợp nhân viên hiểu sai hoặc áp dụng sai định mức công tác phí/chính sách nghỉ phép do tự tìm kiếm tài liệu cũ.
- Chỉ số đo hiệu quả: Độ chính xác câu trả lời >= 90%; Tỷ lệ trích dẫn đúng nguồn tài liệu tương ứng đạt 100% đối với các câu trả lời thành công; Tỷ lệ hài lòng của nhân viên qua khảo sát thử nghiệm >= 85%.

## Phạm vi bản thử nghiệm tối thiểu (MVP)

- Chỉ xử lý: Câu hỏi liên quan trực tiếp đến 02 chủ đề giả lập: Chế độ nghỉ phép tiêu chuẩn và Định mức chi tiêu công tác phí nội địa dựa trên bộ FAQ giả lập đã được chuẩn bị.
- Chưa xử lý: Không kết nối với hệ thống quản lý nhân sự thật để tính toán số ngày phép còn lại; Không phê duyệt tự động các đơn xin nghỉ phép/thanh toán công tác phí; Từ chối các câu hỏi về tiền lương cá nhân, chính sách kỷ luật, hoặc tranh chấp lao động.
- Điều kiện để xem là hoàn thành: Hệ thống chạy ổn định trên n8n workflow, trả về câu trả lời kèm trích dẫn chính xác đối với bộ 10 câu hỏi kiểm thử tiêu chuẩn mà không gặp hiện tượng ảo tưởng thông tin.

## Kiểm soát rủi ro

| Rủi ro | Cách kiểm soát |
| --- | --- |
| Dữ liệu thật hoặc nhạy cảm | Chỉ dùng dữ liệu mô phỏng, không tải tài liệu chính sách thật lên hệ thống. |
| AI trả lời sai | Áp dụng cơ chế Human-in-the-loop (HITL) phê duyệt thủ công cho các câu hỏi phức tạp hoặc có độ tự tin thấp trước khi gửi trả nhân viên. |
| Đầu ra vượt phạm vi | Cài đặt System Prompt nghiêm ngặt, bắt buộc AI từ chối và đề xuất thông tin liên hệ HR nếu câu hỏi nằm ngoài tài liệu cung cấp. |
| Thiếu truy vết | Lưu trữ nhật ký vận hành (đầu vào, tài liệu được truy xuất, câu trả lời sinh ra, phiên bản prompt hệ thống) để hậu kiểm. |

## Điểm con người duyệt

Đối với các câu hỏi phức tạp liên quan đến tính toán kết hợp hoặc khi độ tự tin của mô hình dưới 80%, luồng workflow sẽ dừng lại, gửi bản thảo câu trả lời đến hàng chờ phê duyệt của chuyên viên HR L1. Chuyên viên HR rà soát, chỉnh sửa (nếu cần) và bấm nút "Gửi phản hồi" để gửi tới nhân viên. Đối với câu hỏi đơn giản, nhân viên tự kiểm tra đối chiếu nguồn trích dẫn đính kèm.

## Dữ liệu mô phỏng và bàn giao sang buổi 2

- Dữ liệu mô phỏng cần chuẩn bị: Tệp văn bản `faq-chinh-sach-gia-lap.txt` chứa 15-20 cặp câu hỏi - câu trả lời mẫu về nghỉ phép và công tác phí.
- Quy tắc định tuyến hoặc phân loại: Phân loại câu hỏi đầu vào thành 3 nhóm: "Nghỉ phép", "Công tác phí", và "Không xác định/Phức tạp".
- Điểm con người duyệt: Tạo một giao diện phê duyệt (Approval node) trên n8n sử dụng n8n Webhook hoặc n8n Form Node.
- Trường nhật ký vận hành cần ghi: `session_id_sim`, `timestamp`, `user_question_length`, `detected_intent`, `confidence_score`, `hitl_status`, `response_time_ms`.
