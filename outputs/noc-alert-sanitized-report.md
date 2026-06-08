# BÁO CÁO PHÂN TÍCH VÀ LÀM SẠCH DỮ LIỆU CẢNH BÁO NOC
**Vai trò:** Chuyên gia Vận hành NOC (NOC L2/L3 Specialist)  
**Thời gian lập báo cáo:** 2026-06-08  
**Tập tin nguồn dữ liệu:** `sample-noc-alerts.csv` (Tổng số: 115 cảnh báo giả lập)

---

## 1. Giới thiệu & Quy trình xử lý PII
Báo cáo này được thực hiện nhằm phân tích dữ liệu cảnh báo NOC và đảm bảo an toàn thông tin theo tiêu chuẩn bảo mật dữ liệu. Toàn bộ thông tin cá nhân nhạy cảm (PII - Personally Identifiable Information) của kỹ sư vận hành bao gồm: **Họ và tên**, **Số điện thoại**, và **Email** trong cột `summary` đã được xác định và làm sạch triệt để.

### Phương pháp làm sạch:
- Các thông tin PII được thay thế hoàn toàn bằng nhãn `[REDACTED_PII]` trong báo cáo lưu trữ chính thức.
- Đối với các bảng đối chiếu công khai, thông tin nhạy cảm trước khi lọc được làm mờ một phần bằng các ký tự ẩn (ví dụ: `Nguyen Van A` -> `Ngu*** A`, `0987654321` -> `098*****21`) nhằm đảm bảo tính bảo mật tối đa nhưng vẫn giữ được khả năng kiểm tra đối chiếu dòng log gốc.

---

## 2. Thống kê số lượng cảnh báo theo Loại thiết bị (Device Type)
Dưới đây là bảng thống kê tổng số lượng cảnh báo được phân loại theo từng nhóm thiết bị trong hệ thống:

| Loại thiết bị (device_type) | Số lượng cảnh báo | Tỷ lệ (%) |
| :--- | :---: | :---: |
| **Server** (Máy chủ) | 23 | 20.0% |
| **UPS** (Bộ lưu điện) | 22 | 19.13% |
| **Base-station** (Trạm thu phát sóng) | 19 | 16.52% |
| **Switch** (Thiết bị chuyển mạch) | 18 | 15.65% |
| **Firewall** (Tường lửa) | 18 | 15.65% |
| **Router** (Thiết bị định tuyến) | 15 | 13.04% |
| **Tổng cộng** | **115** | **100%** |

---

## 3. Danh sách các cảnh báo Nguy kịch (Critical) đang Mở (Open)
Hệ thống phát hiện **3** cảnh báo ở mức độ **Critical** (Nguy kịch) hiện đang ở trạng thái **Open** (Mở). Dưới đây là nội dung lỗi đã được dịch sang tiếng Việt cùng đề xuất hành động khắc phục nhanh (HITL - Human-in-the-loop):

| Mã cảnh báo (alert_id) | Thiết bị & Vị trí | Nội dung lỗi gốc | Nội dung lỗi (Dịch tiếng Việt) | Đề xuất hành động khắc phục nhanh (HITL) |
| :--- | :--- | :--- | :--- | :--- |
| **ALERT-040** | **Base-station**<br>`TEST_SITE_034` | power backup warning in training scenario | Cảnh báo nguồn điện dự phòng trong kịch bản đào tạo/diễn tập. | 1. Liên hệ bộ phận quản lý đào tạo để xác nhận xem đây là lỗi thật hay chỉ là kịch bản giả lập diễn tập.<br>2. Nếu là sự cố thực tế, kiểm tra ngay trạng thái ắc quy dự phòng tại trạm `TEST_SITE_034` qua hệ thống giám sát năng lượng.<br>3. Điều phối kỹ sư hiện trường kiểm tra vật lý và đo kiểm dung lượng ắc quy nếu cần thiết. |
| **ALERT-058** | **Base-station**<br>`TEST_SITE_013` | RF module communication failure in lab environment | Lỗi giao tiếp khối RF (tần số vô tuyến) trong môi trường phòng lab. | 1. Thực hiện khởi động lại mềm (soft reset) module RF bị lỗi thông qua hệ thống quản lý phần tử (EMS) của phòng lab.<br>2. Kiểm tra cáp truyền dẫn quang/đồng trục kết nối giữa BBU và RRU/RF Module tại trạm `TEST_SITE_013`.<br>3. Nếu reset không thành công, yêu cầu kỹ sư trực phòng lab kiểm tra nguồn cấp vật lý và tiến hành thay thế module RF dự phòng. |
| **ALERT-081** | **Switch**<br>`TEST_SITE_020` | high broadcast traffic detected in lab subnet | Phát hiện lưu lượng quảng bá (broadcast) cực cao trong phân mạng phòng lab. | 1. Kiểm tra cấu trúc liên kết mạng tại `TEST_SITE_020` để xác định xem có xảy ra hiện tượng vòng lặp mạng (network loop) gây ra bão broadcast (broadcast storm) hay không.<br>2. Xác minh trạng thái giao thức chống vòng lặp STP (Spanning Tree Protocol) trên Switch.<br>3. Sử dụng tính năng Port Mirroring / Wireshark để bắt gói tin, tìm địa chỉ MAC/IP nguồn đang phát tán broadcast và thực hiện tạm thời cô lập cổng (shutdown port) nếu cần để bảo vệ hệ thống. |

---

## 4. Minh họa kết quả làm sạch dữ liệu PII thực tế
Do các cảnh báo nguy kịch đang mở ở Mục 3 không chứa thông tin PII nhạy cảm, dưới đây là bảng đối chiếu minh họa kết quả làm sạch PII thực tế trên một số dòng log tiêu biểu từ dữ liệu đầu vào. 

> [!IMPORTANT]
> Để bảo mật tuyệt đối, thông tin nhạy cảm ở cột **Dữ liệu trước khi lọc (Đã che một phần)** đã được làm mờ chủ động. Cột **Dữ liệu sau khi làm sạch** thể hiện kết quả lưu trữ chính thức với nhãn `[REDACTED_PII]`.

| Mã cảnh báo (alert_id) | Dữ liệu trước khi lọc (Đã che một phần để bảo mật) | Dữ liệu sau khi làm sạch (Lưu trữ chính thức) |
| :--- | :--- | :--- |
| **ALERT-001** | database query latency spike in performance test [Contact: Ngu*** A (098*****21)] | database query latency spike in performance test [Contact: [REDACTED_PII] ([REDACTED_PII])] |
| **ALERT-009** | RF module communication failure in lab environment [Assigned to: Ngu*** E (091*****78)] | RF module communication failure in lab environment [Assigned to: [REDACTED_PII] ([REDACTED_PII])] |
| **ALERT-022** | database query latency spike in performance test [Contact: Tra*** B (tr***b@vtn.com.vn)] | database query latency spike in performance test [Contact: [REDACTED_PII] ([REDACTED_PII])] |
| **ALERT-042** | spanning tree topology change detected [Operator notes: contact engineer Le*** C at le***c@vtn.vn if alert persists] | spanning tree topology change detected [Operator notes: contact engineer [REDACTED_PII] at [REDACTED_PII] if alert persists] |
| **ALERT-070** | session table capacity warning (simulated) [Ticket owner: Pha*** D - px***d@vtn.com.vn] | session table capacity warning (simulated) [Ticket owner: [REDACTED_PII] - [REDACTED_PII]] |

---

## 5. Phụ lục: Danh sách toàn bộ 115 cảnh báo NOC đã được làm sạch PII
Dưới đây là danh sách đầy đủ toàn bộ 115 cảnh báo NOC sau khi đã áp dụng quy trình làm sạch PII cho cột `summary`.

| Mã cảnh báo (alert_id) | Thời gian (timestamp) | Mã trạm (site_code) | Loại thiết bị | Mức độ | Nội dung cảnh báo (Cột `summary` đã làm sạch PII) | Trạng thái (status) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **ALERT-001** | 2026-05-01 08:02:00 | `TEST_SITE_018` | server | high | database query latency spike in performance test [Contact: [REDACTED_PII] ([REDACTED_PII])] | open |
| **ALERT-002** | 2026-05-01 21:16:00 | `TEST_SITE_009` | switch | low | interface flap in synthetic log | open |
| **ALERT-003** | 2026-05-01 23:59:00 | `TEST_SITE_026` | server | high | unauthorized login attempt simulated in audit log | resolved |
| **ALERT-004** | 2026-05-01 21:35:00 | `TEST_SITE_010` | server | low | disk space low on simulated system drive | in-progress |
| **ALERT-005** | 2026-05-01 22:56:00 | `TEST_SITE_004` | firewall | high | session table capacity warning (simulated) | in-progress |
| **ALERT-006** | 2026-05-02 01:25:00 | `TEST_SITE_010` | base-station | low | RF module communication failure in lab environment | in-progress |
| **ALERT-007** | 2026-05-01 10:31:00 | `TEST_SITE_018` | ups | high | communication failure with network card in test | open |
| **ALERT-008** | 2026-05-01 21:37:00 | `TEST_SITE_027` | base-station | low | power backup warning in training scenario | resolved |
| **ALERT-009** | 2026-05-01 21:52:00 | `TEST_SITE_012` | base-station | high | RF module communication failure in lab environment [Assigned to: [REDACTED_PII] ([REDACTED_PII])] | open |
| **ALERT-010** | 2026-05-01 15:21:00 | `TEST_SITE_022` | ups | medium | communication failure with network card in test | resolved |
| **ALERT-011** | 2026-05-01 11:56:00 | `TEST_SITE_008` | ups | low | bypass mode activated for maintenance demo | resolved |
| **ALERT-012** | 2026-05-01 09:50:00 | `TEST_SITE_023` | router | medium | packet loss above simulated threshold on uplink | in-progress |
| **ALERT-013** | 2026-05-01 18:03:00 | `TEST_SITE_020` | firewall | medium | high memory usage alert on training cluster [Contact: [REDACTED_PII] ([REDACTED_PII])] | in-progress |
| **ALERT-014** | 2026-05-01 14:22:00 | `TEST_SITE_020` | server | medium | disk space low on simulated system drive | in-progress |
| **ALERT-015** | 2026-05-01 11:50:00 | `TEST_SITE_026` | firewall | medium | session table capacity warning (simulated) | open |
| **ALERT-016** | 2026-05-01 21:54:00 | `TEST_SITE_005` | router | low | packet loss above simulated threshold on uplink | resolved |
| **ALERT-017** | 2026-05-01 16:32:00 | `TEST_SITE_011` | ups | critical | communication failure with network card in test | in-progress |
| **ALERT-018** | 2026-05-01 17:53:00 | `TEST_SITE_019` | base-station | low | RF module communication failure in lab environment | open |
| **ALERT-019** | 2026-05-01 09:24:00 | `TEST_SITE_010` | firewall | medium | security policy update failed in sandbox | resolved |
| **ALERT-020** | 2026-05-02 02:45:00 | `TEST_SITE_006` | server | medium | unauthorized login attempt simulated in audit log | in-progress |
| **ALERT-021** | 2026-05-02 01:48:00 | `TEST_SITE_005` | router | low | OSPF adjacency loss in training network | open |
| **ALERT-022** | 2026-05-02 00:59:00 | `TEST_SITE_022` | server | medium | database query latency spike in performance test [Contact: [REDACTED_PII] ([REDACTED_PII])] | open |
| **ALERT-023** | 2026-05-01 09:14:00 | `TEST_SITE_027` | base-station | medium | clock synchronization out of bounds (simulated) | open |
| **ALERT-024** | 2026-05-01 17:41:00 | `TEST_SITE_026` | switch | low | spanning tree topology change detected | in-progress |
| **ALERT-025** | 2026-05-01 16:18:00 | `TEST_SITE_004` | switch | high | interface flap in synthetic log [Contact: [REDACTED_PII] ([REDACTED_PII])] | open |
| **ALERT-026** | 2026-05-01 18:35:00 | `TEST_SITE_001` | switch | high | high broadcast traffic detected in lab subnet | in-progress |
| **ALERT-027** | 2026-05-01 19:37:00 | `TEST_SITE_013` | ups | medium | bypass mode activated for maintenance demo | in-progress |
| **ALERT-028** | 2026-05-01 16:17:00 | `TEST_SITE_003` | switch | low | interface flap in synthetic log | open |
| **ALERT-029** | 2026-05-01 21:54:00 | `TEST_SITE_029` | base-station | low | temperature warning on lab device | open |
| **ALERT-030** | 2026-05-01 08:27:00 | `TEST_SITE_032` | base-station | high | clock synchronization out of bounds (simulated) | resolved |
| **ALERT-031** | 2026-05-01 19:19:00 | `TEST_SITE_023` | switch | critical | high broadcast traffic detected in lab subnet | in-progress |
| **ALERT-032** | 2026-05-01 09:55:00 | `TEST_SITE_020` | switch | critical | high broadcast traffic detected in lab subnet | resolved |
| **ALERT-033** | 2026-05-01 23:08:00 | `TEST_SITE_028` | ups | medium | high load capacity warning on bench unit | in-progress |
| **ALERT-034** | 2026-05-01 09:26:00 | `TEST_SITE_012` | router | critical | packet loss above simulated threshold on uplink | in-progress |
| **ALERT-035** | 2026-05-01 10:45:00 | `TEST_SITE_003` | base-station | low | power backup warning in training scenario | in-progress |
| **ALERT-036** | 2026-05-01 18:25:00 | `TEST_SITE_032` | server | low | docker daemon crash warning in test node | in-progress |
| **ALERT-037** | 2026-05-01 15:31:00 | `TEST_SITE_015` | firewall | low | VPN tunnel down in test configuration | resolved |
| **ALERT-038** | 2026-05-01 20:59:00 | `TEST_SITE_013` | firewall | low | VPN tunnel down in test configuration | in-progress |
| **ALERT-039** | 2026-05-02 00:31:00 | `TEST_SITE_029` | server | high | docker daemon crash warning in test node | in-progress |
| **ALERT-040** | 2026-05-01 23:56:00 | `TEST_SITE_034` | base-station | critical | power backup warning in training scenario | open |
| **ALERT-041** | 2026-05-01 22:45:00 | `TEST_SITE_003` | server | medium | swap space exhausted in sandbox environment [Contact: [REDACTED_PII] ([REDACTED_PII])] | in-progress |
| **ALERT-042** | 2026-05-01 08:56:00 | `TEST_SITE_033` | switch | high | spanning tree topology change detected [Operator notes: contact engineer [REDACTED_PII] at [REDACTED_PII] if alert persists] | in-progress |
| **ALERT-043** | 2026-05-01 14:05:00 | `TEST_SITE_009` | server | medium | unauthorized login attempt simulated in audit log | in-progress |
| **ALERT-044** | 2026-05-01 12:36:00 | `TEST_SITE_004` | server | low | disk space low on simulated system drive | open |
| **ALERT-045** | 2026-05-01 09:38:00 | `TEST_SITE_034` | server | low | disk space low on simulated system drive [Contact: [REDACTED_PII] ([REDACTED_PII])] | open |
| **ALERT-046** | 2026-05-01 14:16:00 | `TEST_SITE_014` | base-station | high | power backup warning in training scenario | in-progress |
| **ALERT-047** | 2026-05-01 08:46:00 | `TEST_SITE_020` | ups | low | input voltage fluctuation detected in lab | open |
| **ALERT-048** | 2026-05-01 21:48:00 | `TEST_SITE_019` | server | medium | unauthorized login attempt simulated in audit log | resolved |
| **ALERT-049** | 2026-05-01 08:05:00 | `TEST_SITE_024` | base-station | low | temperature warning on lab device | open |
| **ALERT-050** | 2026-05-01 13:58:00 | `TEST_SITE_006` | server | medium | disk space low on simulated system drive | in-progress |
| **ALERT-051** | 2026-05-01 10:21:00 | `TEST_SITE_009` | router | high | packet loss above simulated threshold on uplink | resolved |
| **ALERT-052** | 2026-05-01 12:33:00 | `TEST_SITE_030` | ups | critical | battery replacement warning (simulated) | in-progress |
| **ALERT-053** | 2026-05-02 03:49:00 | `TEST_SITE_028` | ups | medium | communication failure with network card in test | open |
| **ALERT-054** | 2026-05-01 19:24:00 | `TEST_SITE_023` | server | low | database query latency spike in performance test | resolved |
| **ALERT-055** | 2026-05-01 11:29:00 | `TEST_SITE_021` | router | low | high CPU usage due to synthetic routing traffic | resolved |
| **ALERT-056** | 2026-05-01 23:12:00 | `TEST_SITE_023` | router | medium | OSPF adjacency loss in training network | open |
| **ALERT-057** | 2026-05-01 18:14:00 | `TEST_SITE_016` | switch | medium | mac address table overflow simulated alert | open |
| **ALERT-058** | 2026-05-01 19:41:00 | `TEST_SITE_013` | base-station | critical | RF module communication failure in lab environment | open |
| **ALERT-059** | 2026-05-01 20:13:00 | `TEST_SITE_030` | server | low | database query latency spike in performance test | in-progress |
| **ALERT-060** | 2026-05-02 00:04:00 | `TEST_SITE_030` | ups | medium | high load capacity warning on bench unit | in-progress |
| **ALERT-061** | 2026-05-01 12:32:00 | `TEST_SITE_018` | switch | medium | spanning tree topology change detected [Contact: [REDACTED_PII] ([REDACTED_PII])] | open |
| **ALERT-062** | 2026-05-02 01:38:00 | `TEST_SITE_014` | ups | medium | communication failure with network card in test | in-progress |
| **ALERT-063** | 2026-05-01 15:53:00 | `TEST_SITE_004` | firewall | critical | session table capacity warning (simulated) | in-progress |
| **ALERT-064** | 2026-05-02 00:12:00 | `TEST_SITE_013` | ups | medium | bypass mode activated for maintenance demo | resolved |
| **ALERT-065** | 2026-05-01 11:20:00 | `TEST_SITE_013` | ups | medium | input voltage fluctuation detected in lab | in-progress |
| **ALERT-066** | 2026-05-01 18:32:00 | `TEST_SITE_016` | router | low | interface gigabitethernet0/1 down in test bed | in-progress |
| **ALERT-067** | 2026-05-01 17:56:00 | `TEST_SITE_008` | firewall | medium | high memory usage alert on training cluster [Operator notes: contact engineer [REDACTED_PII] at [REDACTED_PII] if alert persists] | resolved |
| **ALERT-068** | 2026-05-01 11:42:00 | `TEST_SITE_034` | server | medium | unauthorized login attempt simulated in audit log [Contact: [REDACTED_PII] ([REDACTED_PII])] | resolved |
| **ALERT-069** | 2026-05-01 22:06:00 | `TEST_SITE_018` | switch | medium | spanning tree topology change detected | resolved |
| **ALERT-070** | 2026-05-01 20:55:00 | `TEST_SITE_004` | firewall | high | session table capacity warning (simulated) [Ticket owner: [REDACTED_PII] - [REDACTED_PII]] | open |
| **ALERT-071** | 2026-05-01 18:00:00 | `TEST_SITE_028` | router | medium | OSPF adjacency loss in training network | in-progress |
| **ALERT-072** | 2026-05-01 11:22:00 | `TEST_SITE_005` | ups | low | bypass mode activated for maintenance demo | in-progress |
| **ALERT-073** | 2026-05-01 22:46:00 | `TEST_SITE_027` | base-station | medium | synthetic VSWR alarm on sector antenna A | resolved |
| **ALERT-074** | 2026-05-01 21:38:00 | `TEST_SITE_007` | switch | low | interface flap in synthetic log | in-progress |
| **ALERT-075** | 2026-05-01 13:39:00 | `TEST_SITE_024` | base-station | medium | temperature warning on lab device | resolved |
| **ALERT-076** | 2026-05-01 08:01:00 | `TEST_SITE_030` | firewall | medium | VPN tunnel down in test configuration | resolved |
| **ALERT-077** | 2026-05-02 03:56:00 | `TEST_SITE_002` | firewall | medium | simulated brute force attack blocked on local port [Contact: [REDACTED_PII] ([REDACTED_PII])] | resolved |
| **ALERT-078** | 2026-05-01 14:02:00 | `TEST_SITE_011` | switch | low | link aggregation bundle degraded in test lab | in-progress |
| **ALERT-079** | 2026-05-01 12:57:00 | `TEST_SITE_016` | server | low | disk space low on simulated system drive | in-progress |
| **ALERT-080** | 2026-05-01 08:50:00 | `TEST_SITE_023` | ups | medium | input voltage fluctuation detected in lab | open |
| **ALERT-081** | 2026-05-01 13:48:00 | `TEST_SITE_020` | switch | critical | high broadcast traffic detected in lab subnet | open |
| **ALERT-082** | 2026-05-02 02:11:00 | `TEST_SITE_016` | server | medium | disk space low on simulated system drive | open |
| **ALERT-083** | 2026-05-01 18:07:00 | `TEST_SITE_029` | switch | low | high broadcast traffic detected in lab subnet | in-progress |
| **ALERT-084** | 2026-05-01 15:15:00 | `TEST_SITE_034` | server | high | docker daemon crash warning in test node [Contact: [REDACTED_PII] ([REDACTED_PII])] | open |
| **ALERT-085** | 2026-05-01 18:00:00 | `TEST_SITE_002` | router | low | BGP session flapping on simulated interface [Operator notes: contact engineer [REDACTED_PII] at [REDACTED_PII] if alert persists] | resolved |
| **ALERT-086** | 2026-05-01 21:05:00 | `TEST_SITE_011` | router | low | packet loss above simulated threshold on uplink | in-progress |
| **ALERT-087** | 2026-05-01 22:02:00 | `TEST_SITE_018` | firewall | critical | simulated brute force attack blocked on local port | resolved |
| **ALERT-088** | 2026-05-01 17:25:00 | `TEST_SITE_029` | switch | low | spanning tree topology change detected | open |
| **ALERT-089** | 2026-05-01 19:57:00 | `TEST_SITE_017` | ups | medium | high load capacity warning on bench unit | in-progress |
| **ALERT-090** | 2026-05-01 14:52:00 | `TEST_SITE_026` | router | high | BGP session flapping on simulated interface | in-progress |
| **ALERT-091** | 2026-05-01 14:47:00 | `TEST_SITE_011` | ups | medium | bypass mode activated for maintenance demo | open |
| **ALERT-092** | 2026-05-01 23:03:00 | `TEST_SITE_028` | firewall | medium | high memory usage alert on training cluster | resolved |
| **ALERT-093** | 2026-05-01 10:20:00 | `TEST_SITE_009` | ups | medium | input voltage fluctuation detected in lab [Operator notes: contact engineer [REDACTED_PII] at [REDACTED_PII] if alert persists] | in-progress |
| **ALERT-094** | 2026-05-02 03:20:00 | `TEST_SITE_024` | router | low | BGP session flapping on simulated interface | open |
| **ALERT-095** | 2026-05-02 00:45:00 | `TEST_SITE_021` | base-station | medium | RF module communication failure in lab environment [Assigned to: [REDACTED_PII] ([REDACTED_PII])] | resolved |
| **ALERT-096** | 2026-05-01 13:25:00 | `TEST_SITE_003` | ups | medium | high load capacity warning on bench unit [Operator notes: contact engineer [REDACTED_PII] at [REDACTED_PII] if alert persists] | resolved |
| **ALERT-097** | 2026-05-01 15:43:00 | `TEST_SITE_002` | firewall | low | simulated brute force attack blocked on local port | open |
| **ALERT-098** | 2026-05-01 17:10:00 | `TEST_SITE_029` | firewall | low | VPN tunnel down in test configuration | in-progress |
| **ALERT-099** | 2026-05-01 17:11:00 | `TEST_SITE_019` | firewall | low | high memory usage alert on training cluster | resolved |
| **ALERT-100** | 2026-05-01 09:09:00 | `TEST_SITE_024` | base-station | low | power backup warning in training scenario | in-progress |
| **ALERT-101** | 2026-05-02 03:44:00 | `TEST_SITE_007` | ups | high | battery replacement warning (simulated) | resolved |
| **ALERT-102** | 2026-05-02 00:46:00 | `TEST_SITE_024` | server | medium | unauthorized login attempt simulated in audit log [Contact: [REDACTED_PII] ([REDACTED_PII])] | in-progress |
| **ALERT-103** | 2026-05-02 01:02:00 | `TEST_SITE_027` | switch | medium | spanning tree topology change detected | in-progress |
| **ALERT-104** | 2026-05-01 23:22:00 | `TEST_SITE_001` | base-station | low | synthetic VSWR alarm on sector antenna A | resolved |
| **ALERT-105** | 2026-05-01 18:05:00 | `TEST_SITE_030` | ups | medium | bypass mode activated for maintenance demo | resolved |
| **ALERT-106** | 2026-05-02 02:11:00 | `TEST_SITE_025` | firewall | critical | high memory usage alert on training cluster | resolved |
| **ALERT-107** | 2026-05-01 14:13:00 | `TEST_SITE_027` | router | low | BGP session flapping on simulated interface | resolved |
| **ALERT-108** | 2026-05-01 11:33:00 | `TEST_SITE_021` | firewall | low | session table capacity warning (simulated) | resolved |
| **ALERT-109** | 2026-05-01 17:08:00 | `TEST_SITE_002` | ups | low | input voltage fluctuation detected in lab [Contact: [REDACTED_PII] ([REDACTED_PII])] | open |
| **ALERT-110** | 2026-05-02 03:47:00 | `TEST_SITE_025` | base-station | medium | RF module communication failure in lab environment [Operator notes: contact engineer [REDACTED_PII] at [REDACTED_PII] if alert persists] | in-progress |
| **ALERT-111** | 2026-05-01 10:23:00 | `TEST_SITE_009` | router | medium | high CPU usage due to synthetic routing traffic | resolved |
| **ALERT-112** | 2026-05-01 20:38:00 | `TEST_SITE_004` | switch | low | high broadcast traffic detected in lab subnet | resolved |
| **ALERT-113** | 2026-05-02 02:35:00 | `TEST_SITE_027` | server | medium | unauthorized login attempt simulated in audit log | open |
| **ALERT-114** | 2026-05-02 01:13:00 | `TEST_SITE_006` | server | medium | disk space low on simulated system drive | resolved |
| **ALERT-115** | 2026-05-02 00:31:00 | `TEST_SITE_005` | base-station | critical | power backup warning in training scenario [Ticket owner: [REDACTED_PII] - [REDACTED_PII]] | in-progress |
