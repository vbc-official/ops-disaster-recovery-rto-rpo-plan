# Xây dựng Kế hoạch phục hồi sau thảm họa (DRP) với mục tiêu RTO và RPO

> **Nhóm chuyên môn:** Hạ tầng Cloud, VPS, DevOps & SecOps | **Kho độc lập:** `vbc-official/ops-disaster-recovery-rto-rpo-plan` | **Giấy phép:** MIT

Thiết kế Kế hoạch phục hồi sau thảm họa (Disaster Recovery Plan - DRP) hoàn chỉnh cho hệ thống doanh nghiệp: phân loại mức độ nghiêm trọng thảm họa, định nghĩa chỉ số RTO/RPO theo từng dịch vụ, quy trình chuyển vùng/khởi tạo lại hạ tầng và lịch diễn tập định kỳ.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Xây dựng Kế hoạch phục hồi sau thảm họa (DRP) với mục tiêu RTO và RPO** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Doanh nghiệp cần bản kế hoạch DRP chính thức để ứng phó khi trung tâm dữ liệu (Region/AZ) gặp sự cố lớn, mất toàn bộ VPS hoặc tài khoản Cloud bị khóa.
- Cần thống nhất giữa Ban giám đốc và Kỹ thuật về thời gian gián đoạn tối đa chấp nhận được (RTO) và mức mất dữ liệu tối đa (RPO).
- Đáp ứng yêu cầu kiểm toán ISO 27001, PCI-DSS hoặc hồ sơ năng lực khi đấu thầu dự án lớn.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `ops-disaster-recovery-rto-rpo-plan` để thực hiện: Xây dựng Kế hoạch phục hồi sau thảm họa (DRP) với mục tiêu RTO và RPO."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Xây dựng Kế hoạch phục hồi sau thảm họa (DRP) với mục tiêu RTO và RPO."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Xây dựng Kế hoạch phục hồi sau thảm họa (DRP) với mục tiêu RTO và RPO."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- ISO 22301 (Business Continuity Management) và ISO/IEC 27031 (ICT Readiness for Business Continuity).
- NIST SP 800-34 Rev. 1 (Contingency Planning Guide for Federal Information Systems).
- Phân loại chiến lược DR (Backup & Restore, Pilot Light, Warm Standby, Multi-site Active-Active) phù hợp với ngân sách.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Danh mục dịch vụ trọng yếu (Tiering)** | Phân hạng dịch vụ (Tier 0: Auth/Payment/Core DB; Tier 1: Web/API chính; Tier 2: Báo cáo/Nội bộ). |
| **Mục tiêu RTO & RPO cam kết** | RTO (Recovery Time Objective - thời gian tối đa để khôi phục) và RPO (Recovery Point Objective - lượng dữ liệu mất tối đa tính theo thời gian). |
| **Tài sản hạ tầng & Phụ thuộc bên thứ ba** | Cloud Provider, DNS (Cloudflare), Object Storage (S3/R2), Payment Gateway, Repo Git. |
| **Danh sách nhân sự ứng cứu (DR Team)** | Vai trò chỉ huy (Incident Commander), kỹ thuật hạ tầng, DBA, truyền thông khách hàng. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Danh mục dịch vụ trọng yếu (Tiering)": "<Phân hạng dịch vụ (Tier 0: Auth/Payment/Core DB;>",
  "Mục tiêu RTO & RPO cam kết": "<RTO (Recovery Time Objective - thời gian tối đa >",
  "Tài sản hạ tầng & Phụ thuộc bên thứ ba": "<Cloud Provider, DNS (Cloudflare), Object Storage>",
  "Danh sách nhân sự ứng cứu (DR Team)": "<Vai trò chỉ huy (Incident Commander), kỹ thuật h>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Phân tích tác động kinh doanh (BIA) và chốt RTO/RPO từng Tier
  - Cùng lãnh đạo xác định chi phí thiệt hại nếu hệ thống ngưng 1 giờ, 4 giờ, 24 giờ để chốt chỉ số RTO và RPO thực tế (tránh đặt RTO = 5 phút khi ngân sách chỉ đủ mô hình Backup & Restore).
  - Lập bảng ánh xạ phụ thuộc: ứng dụng chính cần những gì để chạy (DNS, SSL, DB, Redis, S3, Secrets).

### Bước 2: Chuẩn hóa Hạ tầng dưới dạng Mã (IaC) & Tài liệu dựng lại
  - Lưu trữ toàn bộ cấu hình Nginx/Caddy, Docker Compose, Terraform/Ansible script và biến môi trường mẫu trong kho dự phòng độc lập (không chỉ nằm trên VPS Production).
  - Đảm bảo mọi tài khoản quan trọng (Cloudflare DNS, Domain Registrar, Kho Backup Offsite, GitHub) đều có ít nhất 2 người nắm quyền dự phòng (Break-glass Account) có MFA phần cứng hoặc mã khôi phục lưu két an toàn.

### Bước 3: Viết Runbook khôi phục chi tiết từng bước cho các kịch bản thảm họa
  - Xây dựng Runbook cụ thể cho 3 kịch bản lớn: (1) Hỏng/Mất VPS chính -> Dựng VPS mới khác Region/Provider + Restore DB; (2) Lỗi dữ liệu DB nghiêm trọng -> Khôi phục PITR; (3) Sập nhà cung cấp Cloud chính -> Chuyển DNS sang hạ tầng dự phòng.
  - Ghi rõ từng câu lệnh, thứ tự ưu tiên khôi phục (DNS/Network -> Secrets -> Database -> Storage -> App -> Reverse Proxy -> Healthcheck) và ước lượng thời gian từng bước.

### Bước 4: Thiết lập quy trình truyền thông khủng hoảng
  - Chuẩn bị sẵn mẫu thông báo bảo trì/sự cố trên trang Status Page (hoặc Cloudflare Worker tĩnh) để trấn an người dùng khi hệ thống chính đang khôi phục.
  - Xác định kênh liên lạc dự phòng (nhóm chat/số điện thoại) trong trường hợp hệ thống email hoặc server chat nội bộ của công ty cũng bị sập.

### Bước 5: Diễn tập DR định kỳ (Tabletop & Live GameDay)
  - Tổ chức diễn tập giả lập (GameDay) mỗi 6 tháng: thử dựng hệ thống trên một máy chủ trắng hoàn toàn từ dữ liệu Backup Offsite và đo đồng hồ bấm giờ thực tế.
  - Cập nhật lại Runbook ngay sau mỗi buổi diễn tập nếu phát hiện bước nào bị thiếu thông tin hoặc thời gian thực tế vượt quá RTO cam kết.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Quy tắc Thực tế RTO/RPO: Tổng thời gian thực hiện các bước trong Runbook (Dựng máy + Tải Backup + Restore DB + Trỏ DNS) BẮT BUỘC phải nhỏ hơn hoặc bằng RTO đã cam kết.
- Không đặt toàn bộ trứng vào một giỏ: Kho lưu trữ Backup, Mã nguồn, DNS và Secret Manager không nên phụ thuộc vào duy nhất một VPS hoặc một Region.
- Tài khoản Break-glass (khẩn cấp) phải được kiểm tra hoạt động định kỳ mỗi 6 tháng.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Viết tài liệu DRP thật đẹp nhưng lưu file Word/PDF đó ngay trên hệ thống nội bộ hoặc VPS đang chạy - khi thảm họa xảy ra không mở được tài liệu để làm theo.
- [!] Cam kết RTO 15 phút với khách hàng nhưng kích thước Database 200GB mất tới 90 phút chỉ để tải từ S3 và pg_restore.
- [!] Quên tính thời gian lan truyền DNS (TTL) hoặc quên chuẩn bị sẵn danh sách biến môi trường Production ở nơi an toàn.

### Checklist đầu ra bắt buộc
- [ ] Tài liệu DRP hoàn chỉnh có bảng phân hạng dịch vụ và cam kết RTO/RPO.
- [ ] Bộ Runbook dựng lại hạ tầng từ con số 0 (Zero-to-One Recovery) kèm thứ tự phụ thuộc.
- [ ] Bản sao lưu cấu hình hạ tầng, Secrets dự phòng và thông tin Break-glass được lưu trữ độc lập.
- [ ] Biên bản diễn tập DR thực tế ghi nhận RTO/RPO đo được và các điểm cải tiến.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/ops-disaster-recovery-rto-rpo-plan.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\ops-disaster-recovery-rto-rpo-plan` (Windows) hoặc `~/.gemini/config/plugins/ops-disaster-recovery-rto-rpo-plan` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/ops-disaster-recovery-rto-rpo-plan/` vào `.agents/skills/ops-disaster-recovery-rto-rpo-plan` hoặc `.claude/skills/ops-disaster-recovery-rto-rpo-plan`.

### Cấu trúc tệp trong Repository
```text
ops-disaster-recovery-rto-rpo-plan/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/ops-disaster-recovery-rto-rpo-plan/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
