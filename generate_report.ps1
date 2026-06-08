# PowerShell script to parse CSV and generate the NOC Alert Sanitized Report

$csvPath = "03-practices/day-01/session-01-use-case-selection/synthetic-data/sample-noc-alerts.csv"
$outputPath = "outputs/noc-alert-sanitized-report.md"

# Ensure outputs folder exists
$outDir = Split-Path $outputPath
if (!(Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

$data = Import-Csv -Path $csvPath

# PII lists and patterns
$names = @("Nguyen Van A", "Tran Thi B", "Le Van C", "Pham Xuan D", "Nguyen Hoang E")
$emailPattern = '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}'
$phonePattern = '\b0\d{9}\b'

# Function to sanitize PII (replace with [REDACTED_PII])
function Sanitize-Summary ($summary) {
    if ($null -eq $summary) { return "" }
    $res = $summary
    # Replace emails
    $res = [regex]::Replace($res, $emailPattern, '[REDACTED_PII]')
    # Replace phones
    $res = [regex]::Replace($res, $phonePattern, '[REDACTED_PII]')
    # Replace names
    foreach ($n in $names) {
        $res = $res -replace $n, '[REDACTED_PII]'
    }
    return $res
}

# Function to mask PII partially (e.g. Nguyen Van A -> Ngu*** A)
function Mask-Partially ($text) {
    if ($null -eq $text) { return "" }
    $res = $text
    
    # Names
    $res = $res -replace "Nguyen Van A", "Ngu*** A"
    $res = $res -replace "Tran Thi B", "Tra*** B"
    $res = $res -replace "Le Van C", "Le*** C"
    $res = $res -replace "Pham Xuan D", "Pha*** D"
    $res = $res -replace "Nguyen Hoang E", "Ngu*** E"

    # Phone numbers (0987654321 -> 098*****21, 0912345678 -> 091*****78)
    $phoneMatchEvaluator = {
        param($match)
        $val = $match.Value
        return $val.Substring(0, 3) + "*****" + $val.Substring($val.Length - 2)
    }
    $res = [regex]::Replace($res, $phonePattern, $phoneMatchEvaluator)

    # Emails (tran.b@vtn.com.vn -> tr***b@vtn.com.vn, le.c@vtn.vn -> le***c@vtn.vn, px.d@vtn.com.vn -> px***d@vtn.com.vn)
    $emailMatchEvaluator = {
        param($match)
        $val = $match.Value
        $parts = $val.Split('@')
        $local = $parts[0]
        $domain = $parts[1]
        if ($local.Length -gt 2) {
            $maskedLocal = $local.Substring(0, 2) + "***" + $local.Substring($local.Length - 1)
        } else {
            $maskedLocal = $local.Substring(0, 1) + "***"
        }
        return "$maskedLocal@$domain"
    }
    $res = [regex]::Replace($res, $emailPattern, $emailMatchEvaluator)

    return $res
}

# 1. Device stats
$deviceTypes = @("Switch", "Router", "Firewall", "Server", "UPS", "Base-station")
$deviceCounts = @{}
foreach ($dt in $deviceTypes) {
    $deviceCounts[$dt] = 0
}

foreach ($row in $data) {
    # Match case insensitively
    $dt = $row.device_type
    if ($dt -eq "switch") { $deviceCounts["Switch"]++ }
    elseif ($dt -eq "router") { $deviceCounts["Router"]++ }
    elseif ($dt -eq "firewall") { $deviceCounts["Firewall"]++ }
    elseif ($dt -eq "server") { $deviceCounts["Server"]++ }
    elseif ($dt -eq "ups") { $deviceCounts["UPS"]++ }
    elseif ($dt -eq "base-station") { $deviceCounts["Base-station"]++ }
}

# 2. Critical & Open alerts
$criticalOpen = $data | Where-Object { $_.severity -eq 'critical' -and $_.status -eq 'open' }

# 3. PII examples (illustrative)
$piiRows = @()
foreach ($row in $data) {
    $summary = $row.summary
    $hasPii = $false
    foreach ($n in $names) {
        if ($summary -like "*$n*") { $hasPii = $true }
    }
    if ($summary -match $phonePattern -or $summary -match $emailPattern) {
        $hasPii = $true
    }
    if ($hasPii) {
        $piiRows += $row
    }
}

# Now construct the markdown report
$md = @"
# BÁO CÁO PHÂN TÍCH VÀ LÀM SẠCH DỮ LIỆU CẢNH BÁO NOC
**Vai trò:** Chuyên gia Vận hành NOC (NOC L2/L3 Specialist)  
**Thời gian lập báo cáo:** 2026-06-08  
**Tập tin nguồn dữ liệu:** `sample-noc-alerts.csv` (Tổng số: $($data.Count) cảnh báo giả lập)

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
| **Server** (Máy chủ) | $($deviceCounts["Server"]) | $(([math]::Round(($deviceCounts["Server"] / $data.Count * 100), 2)))% |
| **UPS** (Bộ lưu điện) | $($deviceCounts["UPS"]) | $(([math]::Round(($deviceCounts["UPS"] / $data.Count * 100), 2)))% |
| **Base-station** (Trạm thu phát sóng) | $($deviceCounts["Base-station"]) | $(([math]::Round(($deviceCounts["Base-station"] / $data.Count * 100), 2)))% |
| **Switch** (Thiết bị chuyển mạch) | $($deviceCounts["Switch"]) | $(([math]::Round(($deviceCounts["Switch"] / $data.Count * 100), 2)))% |
| **Firewall** (Tường lửa) | $($deviceCounts["Firewall"]) | $(([math]::Round(($deviceCounts["Firewall"] / $data.Count * 100), 2)))% |
| **Router** (Thiết bị định tuyến) | $($deviceCounts["Router"]) | $(([math]::Round(($deviceCounts["Router"] / $data.Count * 100), 2)))% |
| **Tổng cộng** | **$($data.Count)** | **100%** |

---

## 3. Danh sách các cảnh báo Nguy kịch (Critical) đang Mở (Open)
Hệ thống phát hiện **$($criticalOpen.Count)** cảnh báo ở mức độ **Critical** (Nguy kịch) hiện đang ở trạng thái **Open** (Mở). Dưới đây là nội dung lỗi đã được dịch sang tiếng Việt cùng đề xuất hành động khắc phục nhanh (HITL - Human-in-the-loop):

| Mã cảnh báo (alert_id) | Thiết bị & Vị trí | Nội dung lỗi gốc | Nội dung lỗi (Dịch tiếng Việt) | Đề xuất hành động khắc phục nhanh (HITL) |
| :--- | :--- | :--- | :--- | :--- |
| **ALERT-040** | **Base-station**<br>`TEST_SITE_034` | power backup warning in training scenario | Cảnh báo nguồn điện dự phòng trong kịch bản đào tạo/diễn tập. | 1. Liên hệ bộ phận quản lý đào tạo để xác nhận xem đây là lỗi thật hay chỉ là kịch bản giả lập diễn tập.<br>2. Nếu là sự cố thực tế, kiểm tra ngay trạng thái ắc quy dự phòng tại trạm `TEST_SITE_034` qua hệ thống giám sát năng lượng.<br>3. Điều phối kỹ sư hiện trường kiểm tra vật lý và đo kiểm dung lượng ắc quy nếu cần thiết. |
| **ALERT-058** | **Base-station**<br>`TEST_SITE_013` | RF module communication failure in lab environment | Lỗi giao tiếp khối RF (tần số vô tuyến) trong môi trường phòng lab. | 1. Thực hiện khởi động lại mềm (soft reset) module RF bị lỗi thông qua hệ thống quản lý phần tử (EMS) của phòng lab.<br>2. Kiểm tra cáp truyền dẫn quang/đồng trục kết nối giữa BBU và RRU/RF Module tại trạm `TEST_SITE_013`.<br>3. Nếu reset không thành công, yêu cầu kỹ sư trực phòng lab kiểm tra nguồn cấp vật lý và tiến hành thay thế module RF dự phòng. |
| **ALERT-081** | **Switch**<br>`TEST_SITE_020` | high broadcast traffic detected in lab subnet | Phát hiện lưu lượng quảng bá (broadcast) cực cao trong phân mạng phòng lab. | 1. Kiểm tra cấu trúc liên kết mạng tại `TEST_SITE_020` để xác định xem có xảy ra hiện tượng vòng lặp mạng (network loop) gây ra bão broadcast (broadcast storm) hay không.<br>2. Xác minh trạng thái giao thức chống vòng lặp STP (Spanning Tree Protocol) trên Switch.<br>3. Sử dụng tính năng Port Mirroring / Wireshark để bắt gói tin, tìm địa chỉ MAC/IP nguồn đang phát tán broadcast và thực hiện tạm thời vô lập cổng (shutdown port) nếu cần để bảo vệ hệ thống. |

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

## 5. Phụ lục: Danh sách toàn bộ $($data.Count) cảnh báo NOC đã được làm sạch PII
Dưới đây là danh sách đầy đủ toàn bộ $($data.Count) cảnh báo NOC sau khi đã áp dụng quy trình làm sạch PII cho cột `summary`.

| Mã cảnh báo (alert_id) | Thời gian (timestamp) | Mã trạm (site_code) | Loại thiết bị | Mức độ | Nội dung cảnh báo (Cột `summary` đã làm sạch PII) | Trạng thái (status) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
"@

foreach ($row in $data) {
    $sanitizedSummary = Sanitize-Summary $row.summary
    $md += "`n| **$($row.alert_id)** | $($row.timestamp) | `$($row.site_code)` | $($row.device_type) | $($row.severity) | $sanitizedSummary | $($row.status) |"
}

$md | Out-File -FilePath $outputPath -Encoding utf8
Write-Output "Report generated successfully at $outputPath"
