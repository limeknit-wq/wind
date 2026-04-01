#!/usr/bin/env python3
"""
Fix Lombok getter collisions in Java entity files.
Finds fields where UpperCase and lowerCase versions coexist (causing duplicate getter methods),
and renames the UpperCase field based on its @Column Korean name.
"""

import os
import re
import sys
from pathlib import Path
from collections import defaultdict

# Korean prefix → English prefix mapping for collision resolution
KOREAN_TO_ENGLISH = {
    '최종': 'final',
    '초회': 'first',
    '합계': 'total',
    '총': 'total',
    '전월': 'previousMonth',
    '전전월': 'twoMonthsAgo',
    '당월': 'currentMonth',
    '금월': 'currentMonth',
    '모집': 'recruit',
    '설계': 'design',
    '관련': 'related',
    '담당': 'assigned',
    '등록': 'register',
    '수정': 'modify',
    '잔존': 'residual',
    '환수': 'clawback',
    '관리': 'management',
    '실적': 'performance',
    '기초': 'base',
    '누적': 'accumulated',
    '지급': 'paid',
    '사업': 'business',
    '미유지': 'nonMaintenance',
    '이전': 'previous',
    '배출': 'transfer',
    '직할': 'directControl',
    '그룹': 'group',
    '도입': 'introduction',
    '모': 'parent',
    '폐쇄': 'closed',
    '해외': 'overseas',
    '대표자': 'representative',
    '유치': 'recruit',
    '책임자': 'manager',
    '협회': 'association',
    '소재지': 'location',
    '본지사': 'headBranch',
    '물건': 'object',
    '인수': 'acquisition',
    '차량': 'vehicle',
    '차종': 'vehicleModel',
    '법적': 'legal',
    '배우자': 'spouse',
    '이관': 'transfer',
    '수금': 'collection',
    '접수': 'reception',
    '처리': 'processing',
    '변경': 'change',
    '시작': 'start',
    '종료': 'end',
    '평가': 'evaluation',
    '승감격': 'promotionDemotion',
    '멘토': 'mentor',
    '심사': 'review',
    '분담금': 'contribution',
    '파트마감': 'partClosing',
    '점포영업': 'storeBusiness',
    '화면표시': 'display',
    '소득정산': 'incomeSettlement',
    '지점합산': 'subBranchSum',
    '정기_종신': 'termWholeLife',
    '생손보계': 'lifeNonLifeTotal',
    '근속월': 'tenureMonth',
    '말일자': 'endDate',
    '연체': 'overdue',
    '보증': 'guarantee',
    '자필서명': 'handwrittenSignature',
    '마일리지': 'mileage',
    '블랙박스': 'blackbox',
    '긴급출동': 'emergencyDispatch',
    '주행거리': 'mileageDistance',
    '과거': 'previous',
    '비고': 'remarks',
    '기타': 'etc',
    '특별': 'special',
    '기본': 'base',
    '적용': 'applied',
    '대상': 'target',
    '확인': 'confirm',
    '승인': 'approval',
    '마감': 'closing',
    '정산': 'settlement',
    '예정': 'scheduled',
    '차기': 'next',
    '선수': 'advance',
    '잔여': 'remaining',
    '반환': 'return',
    '차감': 'deduction',
    '가감': 'adjustment',
    '환산': 'converted',
    '유지': 'maintenance',
    '미유지율': 'nonMaintenanceRate',
    '자동차': 'auto',
    '보험사': 'insuranceCompany',
    '업적': 'achievement',
    '출재': 'reinsurance',
    '입금': 'deposit',
    '출금': 'withdrawal',
    '이체': 'transfer',
    '계좌': 'account',
    '은행': 'bank',
    '카드': 'card',
    '세금': 'tax',
    '소득세': 'incomeTax',
    '주민세': 'residentTax',
    '건강보험': 'healthInsurance',
    '국민연금': 'nationalPension',
    '고용보험': 'employmentInsurance',
    '산재보험': 'industrialInsurance',
    '공제': 'deduction',
    '지점장': 'branchManager',
    '본부장': 'headquartersManager',
    '사업단장': 'businessUnitManager',
    '팀장': 'teamManager',
    '대리점': 'agency',
    '신고': 'declaration',
    '폐업': 'closedBusiness',
    '개설': 'opening',
    '개시': 'start',
    '회차': 'installment',
    '납입': 'payment',
    '증권': 'policy',
    '계약': 'contract',
    '상태': 'status',
    '구분': 'category',
    '분류': 'classification',
    '유형': 'type',
    '종목': 'item',
    '상품': 'product',
    '보종': 'insuranceType',
    '수수료': 'commission',
    '보험료': 'premium',
    '환급': 'refund',
    '환급금': 'refundAmount',
    '사원코드': 'employeeCode',
    '사원명': 'employeeName',
    '점포코드': 'storeCode',
    '지점코드': 'branchCode',
    '회사코드': 'companyCode',
    '채널': 'channel',
    '동의': 'consent',
    '동의여부': 'consentYn',
}

# Full Korean column name → English field name (for exact matches or common full names)
FULL_COLUMN_MAP = {
    '최종보험료': 'finalPremium',
    '초회보험료': 'firstPremium',
    '합계보험료': 'totalPremium',
    '환산보험료': 'convertedPremium',
    '모집사원코드': 'recruitEmployeeCode',
    '설계사원코드': 'designEmployeeCode',
    '관련사원코드': 'relatedEmployeeCode',
    '담당사원코드': 'assignedEmployeeCode',
    '등록사원코드': 'registerEmployeeCode',
    '수정사원코드': 'modifyEmployeeCode',
    '접수사원코드': 'receptionEmployeeCode',
    '처리사원코드': 'processingEmployeeCode',
    '수금사원코드': 'collectionEmployeeCode',
    '유치사원코드': 'recruitEmployeeCode',
    '관리수수료': 'managementCommission',
    '실적수수료': 'performanceCommission',
    '환수수수료': 'clawbackCommission',
    '기타수수료': 'otherCommission',
    '지급수수료': 'paidCommission',
    '누적수수료': 'accumulatedCommission',
    '수수료율': 'commissionRate',
    '등록일자': 'registerDate',
    '수정일자': 'modifyDate',
    '접수일자': 'receptionDate',
    '시스템일자': 'systemDate',
    '전월수수료': 'previousMonthCommission',
    '당월수수료': 'currentMonthCommission',
    '환수금액': 'clawbackAmount',
    '잔존리스크': 'residualRisk',
    '리스크총액': 'riskTotal',
    '미유지합계': 'nonMaintenanceTotal',
    '미유지율가중치': 'nonMaintenanceRateWeight',
    '말일자비중': 'endDateRatio',
    '말일자가중치': 'endDateWeight',
    '근속월수': 'tenureMonths',
    '근속월가중치': 'tenureMonthWeight',
    '평가등급': 'evaluationGrade',
    '적용월': 'applyMonth',
    '정기_종신': 'termWholeLife',
    '생손보계': 'lifeNonLifeTotal',
    '도입점포코드': 'introductionStoreCode',
    '직할점포코드': 'directControlStoreCode',
    '과거직할점포코드': 'previousDirectControlStoreCode',
    '그룹지점코드': 'groupBranchCode',
    '협회지점번호': 'associationBranchNumber',
    '협회등록지점장코드': 'associationBranchManagerCode',
    '협회등록지점장명': 'associationBranchManagerName',
    '점포영업유무': 'storeBusinessYn',
    '직할여부': 'directControlYn',
    '이전계약사': 'previousInsuranceCompany',
    '물건구분': 'objectCategory',
    '인수구분': 'acquisitionCategory',
    '차량구분': 'vehicleCategory',
    '차량코드': 'vehicleCode',
    '차종코드': 'vehicleModelCode',
    '차량합계': 'vehicleTotal',
    '자필서명일': 'handwrittenSignatureDate',
    '법적비용': 'legalExpense',
    '배우자번호': 'spouseNumber',
    '배우자명': 'spouseName',
    '이관구분': 'transferCategory',
    '폐쇄일자': 'closedDate',
    '해외여부': 'overseasYn',
    '동의여부': 'consentYn',
    '제적동의': 'expulsionConsent',
    '전화번호': 'telephone2',
    '전월비고': 'previousMonthRemarks',
    '전월전월비고': 'twoMonthsAgoRemarks',
    '비고2': 'remarks2Alt',
    '계약관리': 'contractManagement2',
    '증권번호2': 'policyNumber2Alt',
}


def parse_fields(content):
    """Parse Java field declarations with their @Column annotations or plain fields."""
    fields = []
    lines = content.split('\n')

    i = 0
    while i < len(lines):
        line = lines[i].strip()

        # Look for @Column annotation
        col_match = re.search(r'@Column\s*\(\s*name\s*=\s*"([^"]*)"', line)
        if col_match:
            column_name = col_match.group(1)
            # Look for field declaration in next few lines
            for j in range(i, min(i + 5, len(lines))):
                field_line = lines[j].strip()
                field_match = re.match(r'private\s+(\S+)\s+(\w+)\s*;', field_line)
                if field_match:
                    field_type = field_match.group(1)
                    field_name = field_match.group(2)
                    fields.append({
                        'name': field_name,
                        'type': field_type,
                        'column': column_name,
                        'line_num': j,
                        'col_line_num': i,
                    })
                    break
        else:
            # Also parse plain field declarations (for DTOs without @Column)
            field_match = re.match(r'private\s+(\S+)\s+(\w+)\s*;', line)
            if field_match:
                field_type = field_match.group(1)
                field_name = field_match.group(2)
                # Check this field wasn't already added via @Column
                already_added = any(f['line_num'] == i for f in fields)
                if not already_added:
                    fields.append({
                        'name': field_name,
                        'type': field_type,
                        'column': '',  # No column annotation
                        'line_num': i,
                        'col_line_num': i,
                    })
        i += 1

    return fields


def find_collisions(fields):
    """Find fields that produce the same Lombok getter name."""
    getter_map = defaultdict(list)
    for f in fields:
        # Lombok getter: lowercase first letter
        getter_name = f['name'][0].lower() + f['name'][1:] if f['name'] else f['name']
        getter_map[getter_name].append(f)

    collisions = {}
    for getter_name, field_list in getter_map.items():
        if len(field_list) > 1:
            # Find the uppercase one(s)
            for f in field_list:
                if f['name'][0].isupper():
                    lowercase_field = next((lf for lf in field_list if lf['name'][0].islower()), None)
                    if lowercase_field:
                        collisions[f['name']] = {
                            'upper_field': f,
                            'lower_field': lowercase_field,
                        }

    return collisions


def generate_new_name(upper_field, lower_field):
    """Generate a new field name for the uppercase field based on Korean column name."""
    upper_col = upper_field['column']
    lower_col = lower_field['column']
    upper_name = upper_field['name']
    lower_name = lower_field['name']

    # 1. Try exact match in full column map
    if upper_col in FULL_COLUMN_MAP:
        new_name = FULL_COLUMN_MAP[upper_col]
        # Make sure it doesn't conflict with any existing field
        return new_name

    # 2. Try to find the distinguishing prefix
    # If upper_col ends with lower_col content, the prefix is the difference
    if lower_col and upper_col.endswith(lower_col):
        prefix_kr = upper_col[:-len(lower_col)]
        if prefix_kr in KOREAN_TO_ENGLISH:
            eng_prefix = KOREAN_TO_ENGLISH[prefix_kr]
            new_name = eng_prefix + lower_name[0].upper() + lower_name[1:]
            return new_name

    # 3. Try to find Korean prefix at start of column name
    for kr, en in sorted(KOREAN_TO_ENGLISH.items(), key=lambda x: -len(x[0])):
        if upper_col.startswith(kr) and kr != upper_col:
            remaining = upper_col[len(kr):]
            # Check if remaining part maps to the lowercase field's concept
            new_name = en + lower_name[0].upper() + lower_name[1:]
            return new_name

    # 4. Try translating the full column name
    for kr, en in sorted(KOREAN_TO_ENGLISH.items(), key=lambda x: -len(x[0])):
        if upper_col == kr:
            return en

    # 5. Fallback: add 'Alt' suffix to the lowercased version
    new_name = lower_name + 'Alt'
    return new_name


def get_uppercase_fields(fields):
    """Get all fields that start with uppercase letter."""
    return [f for f in fields if f['name'] and f['name'][0].isupper()]


def apply_renames(content, rename_map):
    """Apply field renames to file content."""
    for old_name, new_name in rename_map.items():
        if old_name == new_name:
            continue

        # Replace field declaration: private Type OldName;
        content = re.sub(
            r'(private\s+\S+\s+)' + re.escape(old_name) + r'(\s*;)',
            r'\g<1>' + new_name + r'\g<2>',
            content
        )

        # Replace in getter calls: entity.getOldName() or .getOldName()
        old_getter = 'get' + old_name[0].upper() + old_name[1:]
        new_getter = 'get' + new_name[0].upper() + new_name[1:]
        content = content.replace(old_getter + '(', new_getter + '(')

        # Replace in setter calls: .setOldName(
        old_setter = 'set' + old_name[0].upper() + old_name[1:]
        new_setter = 'set' + new_name[0].upper() + new_name[1:]
        content = content.replace(old_setter + '(', new_setter + '(')

        # Replace in builder: .oldName(
        content = re.sub(
            r'\.' + re.escape(old_name) + r'\(',
            '.' + new_name + '(',
            content
        )

        # Replace field references: this.OldName = or this.OldName;
        content = content.replace('this.' + old_name + ' ', 'this.' + new_name + ' ')
        content = content.replace('this.' + old_name + ';', 'this.' + new_name + ';')
        content = content.replace('this.' + old_name + ')', 'this.' + new_name + ')')

        # Replace in IdClass inner class field declarations
        # private Type OldName; inside static class Id
        # Already handled by the field declaration regex above

        # Replace root.get("oldName") in Specifications
        content = content.replace('root.get("' + old_name + '")', 'root.get("' + new_name + '")')

    return content


def process_file(filepath, dry_run=False):
    """Process a single Java file for collision fixes."""
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # Check if this file has @Getter annotation (entity or DTO with Lombok)
    if '@Getter' not in content and '@Data' not in content:
        return None, {}

    fields = parse_fields(content)
    if not fields:
        return None, {}

    collisions = find_collisions(fields)
    if not collisions:
        return None, {}

    rename_map = {}
    all_field_names = {f['name'] for f in fields}

    for upper_name, collision_info in collisions.items():
        new_name = generate_new_name(
            collision_info['upper_field'],
            collision_info['lower_field']
        )

        # Ensure no conflict with existing fields
        attempt = 0
        base_name = new_name
        while new_name in all_field_names or new_name in rename_map.values():
            attempt += 1
            new_name = base_name + str(attempt + 1)

        rename_map[upper_name] = new_name
        all_field_names.add(new_name)

    if not rename_map:
        return None, {}

    if dry_run:
        return rename_map, collisions

    new_content = apply_renames(content, rename_map)

    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(new_content)

    return rename_map, collisions


def find_dto_files(entity_dir):
    """Find corresponding DTO directory."""
    # Entity dir: .../domain/entity/
    # DTO dir: .../domain/dto/
    dto_dir = entity_dir.replace('/entity', '/dto')
    if os.path.isdir(dto_dir):
        return dto_dir
    return None


def find_request_files(entity_dir):
    """Find corresponding request directory."""
    req_dir = entity_dir.replace('/entity', '/request')
    if os.path.isdir(req_dir):
        return req_dir
    return None


def main():
    root_dir = '/Users/kimkinam/Desktop/spring/megalife_root_back'
    dry_run = '--dry-run' in sys.argv

    if dry_run:
        print("=== DRY RUN MODE - No files will be modified ===\n")

    modules = [
        'module-hr', 'module-contract', 'module-commission', 'module-compliance',
        'module-auto', 'module-accounting', 'module-board', 'module-system',
        'module-common', 'app'
    ]

    total_files_fixed = 0
    total_renames = 0
    all_results = []

    for module in modules:
        module_path = os.path.join(root_dir, module)
        if not os.path.isdir(module_path):
            continue

        # Find all Java files
        for dirpath, dirnames, filenames in os.walk(module_path):
            for filename in sorted(filenames):
                if not filename.endswith('.java'):
                    continue

                filepath = os.path.join(dirpath, filename)
                rename_map, collisions = process_file(filepath, dry_run=dry_run)

                if rename_map:
                    total_files_fixed += 1
                    total_renames += len(rename_map)

                    rel_path = os.path.relpath(filepath, root_dir)
                    print(f"\n{'[DRY RUN] ' if dry_run else ''}Fixed: {rel_path}")
                    for old_name, new_name in rename_map.items():
                        col_info = collisions.get(old_name, {})
                        upper_col = col_info.get('upper_field', {}).get('column', '?')
                        lower_col = col_info.get('lower_field', {}).get('column', '?')
                        print(f"  {old_name} -> {new_name}  (column: {upper_col}, conflicts with: {lower_col})")

                    all_results.append({
                        'file': rel_path,
                        'renames': rename_map,
                    })

    print(f"\n{'='*60}")
    print(f"Total files {'to fix' if dry_run else 'fixed'}: {total_files_fixed}")
    print(f"Total renames: {total_renames}")

    if dry_run:
        print("\nRun without --dry-run to apply changes.")


if __name__ == '__main__':
    main()
