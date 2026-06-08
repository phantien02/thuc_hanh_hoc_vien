---
mo-ta: Thang cham diem rubbric lua chon bai toan cho troliao-tienpc1
trang-thai: active
phien-ban: v0.1
created-at: 2026-06-08 11:20 +07:00
updated-at: 2026-06-08 11:20 +07:00
---

# Thang chấm điểm (rubbric) lựa chọn bài toán

## Bảng điểm

| Tiêu chí | Điểm tối đa | Câu hỏi kiểm tra | Điểm nhóm tự chấm |
| --- | ---: | --- | ---: |
| Giá trị nghiệp vụ | 20 | Bài toán có giảm thời gian, giảm lỗi hoặc tăng chất lượng đầu ra không? | 18 |
| Tính khả thi trong lớp | 15 | Có thể tạo bản thử nghiệm tối thiểu (MVP) trong 6 buổi không? | 14 |
| Dữ liệu mô phỏng | 15 | Có thể tạo dữ liệu mô phỏng đủ đại diện mà không dùng dữ liệu thật không? | 15 |
| Mức độ đo lường | 10 | Có chỉ số đo hiệu quả tối thiểu không? | 8 |
| Khả năng phát triển | 10 | Bài toán có thể mở rộng sau lớp mà không đổi toàn bộ thiết kế không? | 9 |
| Kiểm soát rủi ro | 20 | Có điểm con người duyệt, logging, trace và guardrail không? | 18 |
| Năng lực AI phù hợp | 10 | AI có phù hợp với tác vụ đọc, tóm tắt, phân loại, trích xuất hoặc tạo nháp không? | 10 |
| Tổng | 100 | | 92 |

## Quy tắc loại nhanh

Loại hoặc thu hẹp bài toán nếu có một trong các điều kiện sau:

- [x] Cần dữ liệu thật của VTN. (Không cần - Đã đạt)
- [x] Cần token thật, API key thật hoặc certificate thật. (Không cần - Đã đạt)
- [x] Cần quyền ghi hoặc thực thi trên hệ thống thật. (Không cần - Đã đạt)
- [x] Không có người duyệt trước khi sử dụng đầu ra. (Có người duyệt - Đã đạt)
- [x] Không mô tả được đầu vào hoặc đầu ra. (Mô tả rõ ràng - Đã đạt)
- [x] Không thể đo hiệu quả tối thiểu. (Đo lường được - Đã đạt)

## Kết luận nhóm

- Bài toán được chọn: Trợ lý chính sách nhân sự giả lập (HR Policy Assistant - Simulation)
- Tổng điểm: 92/100
- Lý do chọn: Bài toán có tính thực tế cao, dữ liệu mô phỏng dễ dàng thực hiện mà không lo ngại rò rỉ dữ liệu thật. Cấu trúc RAG chuẩn rất thích hợp cho việc thực hành xây dựng AI Workflow trên n8n và tối ưu prompt cho LLM. Có sự kiểm soát rủi ro tốt qua cơ chế HITL và hệ thống Guardrails.
- Danh sách quy trình ưu tiên của nhóm:
  1. Phân loại ý định câu hỏi đầu vào (Intent classification).
  2. Truy vấn tài liệu chính sách giả lập (RAG).
  3. Kiểm tra ranh giới an toàn của câu trả lời sinh ra (Guardrail).
  4. Trình duyệt qua chuyên viên HR (HITL) cho các câu hỏi phức tạp hoặc ngoài luồng.
- Điều kiện cần chuẩn bị trước buổi 2 để dựng AI workflow/Case 10:
  - Soạn thảo 15-20 cặp câu hỏi - câu trả lời FAQ giả lập.
  - Chuẩn bị danh sách 10 test cases đa dạng để kiểm thử.
  - Xác lập các tham số ghi log vận hành an toàn.
