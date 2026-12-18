#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="449"
SKILL_SLUG="ops-disaster-recovery-rto-rpo-plan"
REPO_URL="https://github.com/vbc-official/ops-disaster-recovery-rto-rpo-plan.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Danh mục dịch vụ trọng yếu (Tiering)" "Phân hạng dịch vụ (Tier 0: Auth/Payment/Core DB; Tier 1: Web/API chính; Tier 2: Báo cáo/Nội bộ)."
  printf '  - %s: %s\n' "Mục tiêu RTO & RPO cam kết" "RTO (Recovery Time Objective - thời gian tối đa để khôi phục) và RPO (Recovery Point Objective - lượng dữ liệu mất tối đa tính theo thời gian)."
  printf '  - %s: %s\n' "Tài sản hạ tầng & Phụ thuộc bên thứ ba" "Cloud Provider, DNS (Cloudflare), Object Storage (S3/R2), Payment Gateway, Repo Git."
  printf '  - %s: %s\n' "Danh sách nhân sự ứng cứu (DR Team)" "Vai trò chỉ huy (Incident Commander), kỹ thuật hạ tầng, DBA, truyền thông khách hàng."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Tài liệu DRP hoàn chỉnh có bảng phân hạng dịch vụ và cam kết RTO/RPO."
  printf '%s\n' "2. [ ] Bộ Runbook dựng lại hạ tầng từ con số 0 (Zero-to-One Recovery) kèm thứ tự phụ thuộc."
  printf '%s\n' "3. [ ] Bản sao lưu cấu hình hạ tầng, Secrets dự phòng và thông tin Break-glass được lưu trữ độc lập."
  printf '%s\n' "4. [ ] Biên bản diễn tập DR thực tế ghi nhận RTO/RPO đo được và các điểm cải tiến."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Phân tích tác động kinh doanh (BIA) và chốt RTO/RPO từng Tier"
  printf '   - %s\n' "Cùng lãnh đạo xác định chi phí thiệt hại nếu hệ thống ngưng 1 giờ, 4 giờ, 24 giờ để chốt chỉ số RTO và RPO thực tế (tránh đặt RTO = 5 phút khi ngân sách chỉ đủ mô hình Backup & Restore)."
  printf '   - %s\n' "Lập bảng ánh xạ phụ thuộc: ứng dụng chính cần những gì để chạy (DNS, SSL, DB, Redis, S3, Secrets)."
  printf '%s\n' "2. Chuẩn hóa Hạ tầng dưới dạng Mã (IaC) & Tài liệu dựng lại"
  printf '   - %s\n' "Lưu trữ toàn bộ cấu hình Nginx/Caddy, Docker Compose, Terraform/Ansible script và biến môi trường mẫu trong kho dự phòng độc lập (không chỉ nằm trên VPS Production)."
  printf '   - %s\n' "Đảm bảo mọi tài khoản quan trọng (Cloudflare DNS, Domain Registrar, Kho Backup Offsite, GitHub) đều có ít nhất 2 người nắm quyền dự phòng (Break-glass Account) có MFA phần cứng hoặc mã khôi phục lưu két an toàn."
  printf '%s\n' "3. Viết Runbook khôi phục chi tiết từng bước cho các kịch bản thảm họa"
  printf '   - %s\n' "Xây dựng Runbook cụ thể cho 3 kịch bản lớn: (1) Hỏng/Mất VPS chính -> Dựng VPS mới khác Region/Provider + Restore DB; (2) Lỗi dữ liệu DB nghiêm trọng -> Khôi phục PITR; (3) Sập nhà cung cấp Cloud chính -> Chuyển DNS sang hạ tầng dự phòng."
  printf '   - %s\n' "Ghi rõ từng câu lệnh, thứ tự ưu tiên khôi phục (DNS/Network -> Secrets -> Database -> Storage -> App -> Reverse Proxy -> Healthcheck) và ước lượng thời gian từng bước."
  printf '%s\n' "4. Thiết lập quy trình truyền thông khủng hoảng"
  printf '   - %s\n' "Chuẩn bị sẵn mẫu thông báo bảo trì/sự cố trên trang Status Page (hoặc Cloudflare Worker tĩnh) để trấn an người dùng khi hệ thống chính đang khôi phục."
  printf '   - %s\n' "Xác định kênh liên lạc dự phòng (nhóm chat/số điện thoại) trong trường hợp hệ thống email hoặc server chat nội bộ của công ty cũng bị sập."
  printf '%s\n' "5. Diễn tập DR định kỳ (Tabletop & Live GameDay)"
  printf '   - %s\n' "Tổ chức diễn tập giả lập (GameDay) mỗi 6 tháng: thử dựng hệ thống trên một máy chủ trắng hoàn toàn từ dữ liệu Backup Offsite và đo đồng hồ bấm giờ thực tế."
  printf '   - %s\n' "Cập nhật lại Runbook ngay sau mỗi buổi diễn tập nếu phát hiện bước nào bị thiếu thông tin hoặc thời gian thực tế vượt quá RTO cam kết."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Quy tắc Thực tế RTO/RPO: Tổng thời gian thực hiện các bước trong Runbook (Dựng máy + Tải Backup + Restore DB + Trỏ DNS) BẮT BUỘC phải nhỏ hơn hoặc bằng RTO đã cam kết."
  printf '  * %s\n' "Không đặt toàn bộ trứng vào một giỏ: Kho lưu trữ Backup, Mã nguồn, DNS và Secret Manager không nên phụ thuộc vào duy nhất một VPS hoặc một Region."
  printf '  * %s\n' "Tài khoản Break-glass (khẩn cấp) phải được kiểm tra hoạt động định kỳ mỗi 6 tháng."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
