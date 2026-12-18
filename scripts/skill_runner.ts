import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
