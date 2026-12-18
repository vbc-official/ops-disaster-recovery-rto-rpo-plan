<#
.SYNOPSIS
PowerShell runner for standalone skill repository ops-disaster-recovery-rto-rpo-plan.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/ops-disaster-recovery-rto-rpo-plan'
)

$ErrorActionPreference = 'Stop'
$SkillId = '449'
$SkillSlug = 'ops-disaster-recovery-rto-rpo-plan'
$RepoUrl = 'https://github.com/vbc-official/ops-disaster-recovery-rto-rpo-plan.git'

$RequiredInputs = @(
    @{ Field = 'Danh mục dịch vụ trọng yếu (Tiering)'; Detail = 'Phân hạng dịch vụ (Tier 0: Auth/Payment/Core DB; Tier 1: Web/API chính; Tier 2: Báo cáo/Nội bộ).' },
    @{ Field = 'Mục tiêu RTO & RPO cam kết'; Detail = 'RTO (Recovery Time Objective - thời gian tối đa để khôi phục) và RPO (Recovery Point Objective - lượng dữ liệu mất tối đa tính theo thời gian).' },
    @{ Field = 'Tài sản hạ tầng & Phụ thuộc bên thứ ba'; Detail = 'Cloud Provider, DNS (Cloudflare), Object Storage (S3/R2), Payment Gateway, Repo Git.' },
    @{ Field = 'Danh sách nhân sự ứng cứu (DR Team)'; Detail = 'Vai trò chỉ huy (Incident Commander), kỹ thuật hạ tầng, DBA, truyền thông khách hàng.' }
)
$Checklist = @(
    'Tài liệu DRP hoàn chỉnh có bảng phân hạng dịch vụ và cam kết RTO/RPO.',
    'Bộ Runbook dựng lại hạ tầng từ con số 0 (Zero-to-One Recovery) kèm thứ tự phụ thuộc.',
    'Bản sao lưu cấu hình hạ tầng, Secrets dự phòng và thông tin Break-glass được lưu trữ độc lập.',
    'Biên bản diễn tập DR thực tế ghi nhận RTO/RPO đo được và các điểm cải tiến.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Xây dựng Kế hoạch phục hồi sau thảm họa (DRP) với mục tiêu RTO và RPO'
            Category = 'Hạ tầng Cloud, VPS, DevOps & SecOps'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
