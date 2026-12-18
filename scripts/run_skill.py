#!/usr/bin/env python3
"""Python runner and input validator for ops-disaster-recovery-rto-rpo-plan."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "449",
  "slug": "ops-disaster-recovery-rto-rpo-plan",
  "title": "Xây dựng Kế hoạch phục hồi sau thảm họa (DRP) với mục tiêu RTO và RPO",
  "description": "Thiết kế Kế hoạch phục hồi sau thảm họa (Disaster Recovery Plan - DRP) hoàn chỉnh cho hệ thống doanh nghiệp: phân loại mức độ nghiêm trọng thảm họa, định nghĩa chỉ số RTO/RPO theo từng dịch vụ, quy trình chuyển vùng/khởi tạo lại hạ tầng và lịch diễn tập định kỳ.",
  "category": "Hạ tầng Cloud, VPS, DevOps & SecOps",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Danh mục dịch vụ trọng yếu (Tiering)",
      "detail": "Phân hạng dịch vụ (Tier 0: Auth/Payment/Core DB; Tier 1: Web/API chính; Tier 2: Báo cáo/Nội bộ)."
    },
    {
      "field": "Mục tiêu RTO & RPO cam kết",
      "detail": "RTO (Recovery Time Objective - thời gian tối đa để khôi phục) và RPO (Recovery Point Objective - lượng dữ liệu mất tối đa tính theo thời gian)."
    },
    {
      "field": "Tài sản hạ tầng & Phụ thuộc bên thứ ba",
      "detail": "Cloud Provider, DNS (Cloudflare), Object Storage (S3/R2), Payment Gateway, Repo Git."
    },
    {
      "field": "Danh sách nhân sự ứng cứu (DR Team)",
      "detail": "Vai trò chỉ huy (Incident Commander), kỹ thuật hạ tầng, DBA, truyền thông khách hàng."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Phân tích tác động kinh doanh (BIA) và chốt RTO/RPO từng Tier",
      "actions": [
        "Cùng lãnh đạo xác định chi phí thiệt hại nếu hệ thống ngưng 1 giờ, 4 giờ, 24 giờ để chốt chỉ số RTO và RPO thực tế (tránh đặt RTO = 5 phút khi ngân sách chỉ đủ mô hình Backup & Restore).",
        "Lập bảng ánh xạ phụ thuộc: ứng dụng chính cần những gì để chạy (DNS, SSL, DB, Redis, S3, Secrets)."
      ]
    },
    {
      "stepTitle": "Chuẩn hóa Hạ tầng dưới dạng Mã (IaC) & Tài liệu dựng lại",
      "actions": [
        "Lưu trữ toàn bộ cấu hình Nginx/Caddy, Docker Compose, Terraform/Ansible script và biến môi trường mẫu trong kho dự phòng độc lập (không chỉ nằm trên VPS Production).",
        "Đảm bảo mọi tài khoản quan trọng (Cloudflare DNS, Domain Registrar, Kho Backup Offsite, GitHub) đều có ít nhất 2 người nắm quyền dự phòng (Break-glass Account) có MFA phần cứng hoặc mã khôi phục lưu két an toàn."
      ]
    },
    {
      "stepTitle": "Viết Runbook khôi phục chi tiết từng bước cho các kịch bản thảm họa",
      "actions": [
        "Xây dựng Runbook cụ thể cho 3 kịch bản lớn: (1) Hỏng/Mất VPS chính -> Dựng VPS mới khác Region/Provider + Restore DB; (2) Lỗi dữ liệu DB nghiêm trọng -> Khôi phục PITR; (3) Sập nhà cung cấp Cloud chính -> Chuyển DNS sang hạ tầng dự phòng.",
        "Ghi rõ từng câu lệnh, thứ tự ưu tiên khôi phục (DNS/Network -> Secrets -> Database -> Storage -> App -> Reverse Proxy -> Healthcheck) và ước lượng thời gian từng bước."
      ]
    },
    {
      "stepTitle": "Thiết lập quy trình truyền thông khủng hoảng",
      "actions": [
        "Chuẩn bị sẵn mẫu thông báo bảo trì/sự cố trên trang Status Page (hoặc Cloudflare Worker tĩnh) để trấn an người dùng khi hệ thống chính đang khôi phục.",
        "Xác định kênh liên lạc dự phòng (nhóm chat/số điện thoại) trong trường hợp hệ thống email hoặc server chat nội bộ của công ty cũng bị sập."
      ]
    },
    {
      "stepTitle": "Diễn tập DR định kỳ (Tabletop & Live GameDay)",
      "actions": [
        "Tổ chức diễn tập giả lập (GameDay) mỗi 6 tháng: thử dựng hệ thống trên một máy chủ trắng hoàn toàn từ dữ liệu Backup Offsite và đo đồng hồ bấm giờ thực tế.",
        "Cập nhật lại Runbook ngay sau mỗi buổi diễn tập nếu phát hiện bước nào bị thiếu thông tin hoặc thời gian thực tế vượt quá RTO cam kết."
      ]
    }
  ],
  "rules": [
    "Quy tắc Thực tế RTO/RPO: Tổng thời gian thực hiện các bước trong Runbook (Dựng máy + Tải Backup + Restore DB + Trỏ DNS) BẮT BUỘC phải nhỏ hơn hoặc bằng RTO đã cam kết.",
    "Không đặt toàn bộ trứng vào một giỏ: Kho lưu trữ Backup, Mã nguồn, DNS và Secret Manager không nên phụ thuộc vào duy nhất một VPS hoặc một Region.",
    "Tài khoản Break-glass (khẩn cấp) phải được kiểm tra hoạt động định kỳ mỗi 6 tháng."
  ],
  "pitfalls": [
    "Viết tài liệu DRP thật đẹp nhưng lưu file Word/PDF đó ngay trên hệ thống nội bộ hoặc VPS đang chạy - khi thảm họa xảy ra không mở được tài liệu để làm theo.",
    "Cam kết RTO 15 phút với khách hàng nhưng kích thước Database 200GB mất tới 90 phút chỉ để tải từ S3 và pg_restore.",
    "Quên tính thời gian lan truyền DNS (TTL) hoặc quên chuẩn bị sẵn danh sách biến môi trường Production ở nơi an toàn."
  ],
  "checklist": [
    "Tài liệu DRP hoàn chỉnh có bảng phân hạng dịch vụ và cam kết RTO/RPO.",
    "Bộ Runbook dựng lại hạ tầng từ con số 0 (Zero-to-One Recovery) kèm thứ tự phụ thuộc.",
    "Bản sao lưu cấu hình hạ tầng, Secrets dự phòng và thông tin Break-glass được lưu trữ độc lập.",
    "Biên bản diễn tập DR thực tế ghi nhận RTO/RPO đo được và các điểm cải tiến."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
