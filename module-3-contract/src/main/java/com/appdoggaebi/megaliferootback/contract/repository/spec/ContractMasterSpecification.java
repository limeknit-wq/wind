package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaster;
import jakarta.persistence.criteria.Expression;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.Collection;

public class ContractMasterSpecification {

    private ContractMasterSpecification() {
    }

    /**
     * 조직 필터: 모집사원코드가 주어진 사원코드 목록에 포함되는 계약 조회
     */
    public static Specification<ContractMaster> recruitEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("recruitEmployeeCode").in(employeeCodes)
                        : null;
    }

    /**
     * 조직 필터: 수금사원코드가 주어진 사원코드 목록에 포함되는 계약 조회
     */
    public static Specification<ContractMaster> collectionEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("collectionEmployeeCode").in(employeeCodes)
                        : null;
    }

    /**
     * 조직 필터: 모집사원코드 OR 수금사원코드가 주어진 사원코드 목록에 포함
     */
    public static Specification<ContractMaster> orgEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) -> {
            if (employeeCodes == null || employeeCodes.isEmpty()) return null;
            return cb.or(
                    root.get("recruitEmployeeCode").in(employeeCodes),
                    root.get("collectionEmployeeCode").in(employeeCodes)
            );
        };
    }

    public static Specification<ContractMaster> insuranceCompanyCodeEquals(String insuranceCompanyCode) {
        return (root, query, cb) ->
                StringUtils.hasText(insuranceCompanyCode)
                        ? cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode)
                        : null;
    }

    public static Specification<ContractMaster> policyNumberEquals(String policyNumber) {
        return (root, query, cb) ->
                StringUtils.hasText(policyNumber)
                        ? cb.equal(root.get("policyNumber"), policyNumber)
                        : null;
    }

    public static Specification<ContractMaster> contractDateBetween(String contractDateFrom, String contractDateTo) {
        return (root, query, cb) -> {
            String normFrom = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
            String normTo = contractDateTo != null ? contractDateTo.replace("-", "") : null;

            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(root.get("contractDate"), normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(root.get("contractDate"), normFrom);
            } else if (StringUtils.hasText(normTo)) {
                return cb.lessThanOrEqualTo(root.get("contractDate"), normTo);
            }
            return null;
        };
    }

    public static Specification<ContractMaster> contractStatusEquals(String contractStatus) {
        return (root, query, cb) ->
                StringUtils.hasText(contractStatus)
                        ? cb.equal(root.get("contractStatus"), contractStatus)
                        : null;
    }

    public static Specification<ContractMaster> contractorNameContains(String contractorName) {
        return (root, query, cb) ->
                StringUtils.hasText(contractorName)
                        ? cb.like(root.get("contractorName"), "%" + contractorName + "%")
                        : null;
    }

    public static Specification<ContractMaster> insuredNameContains(String insuredName) {
        return (root, query, cb) ->
                StringUtils.hasText(insuredName)
                        ? cb.like(root.get("insuredName"), "%" + insuredName + "%")
                        : null;
    }

    public static Specification<ContractMaster> recruitEmployeeCodeEquals(String recruitEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(recruitEmployeeCode)
                        ? cb.equal(root.get("recruitEmployeeCode"), recruitEmployeeCode)
                        : null;
    }

    public static Specification<ContractMaster> collectionEmployeeCodeEquals(String collectionEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(collectionEmployeeCode)
                        ? cb.equal(root.get("collectionEmployeeCode"), collectionEmployeeCode)
                        : null;
    }

    public static Specification<ContractMaster> contractTypeEquals(String contractType) {
        return (root, query, cb) ->
                StringUtils.hasText(contractType)
                        ? cb.or(cb.equal(root.get("contractType"), contractType), cb.isNull(root.get("contractType")))
                        : null;
    }

    /**
     * 생손보구분 필터: 프론트에서 'life'/'nonlife' 전달 시 DB의 '생%'/'손%' LIKE 매칭
     * DB 실제값: 생보장, 생종, 생연 (생보계) / 손보장, 손종 등 (손보계)
     */
    public static Specification<ContractMaster> insuranceTypeCodeEquals(String insuranceTypeCode) {
        return (root, query, cb) -> {
            if (!StringUtils.hasText(insuranceTypeCode)) return null;
            if ("life".equals(insuranceTypeCode)) {
                return cb.like(root.get("insuranceTypeCode"), "생%");
            } else if ("nonlife".equals(insuranceTypeCode)) {
                return cb.like(root.get("insuranceTypeCode"), "손%");
            }
            return cb.equal(root.get("insuranceTypeCode"), insuranceTypeCode);
        };
    }

    public static Specification<ContractMaster> productGroupEquals(String productGroup) {
        return (root, query, cb) ->
                StringUtils.hasText(productGroup)
                        ? cb.equal(root.get("productGroup"), productGroup)
                        : null;
    }

    public static Specification<ContractMaster> collectionStatusEquals(String collectionStatus) {
        return (root, query, cb) -> {
            if (!StringUtils.hasText(collectionStatus)) return null;
            // "정상" = DB에서 수금상태가 NULL인 건 (동적 계산에서 연체/실효가 아닌 건)
            if ("정상".equals(collectionStatus)) {
                return cb.or(
                        cb.isNull(root.get("Status")),
                        cb.equal(root.get("Status"), ""),
                        cb.equal(root.get("Status"), "정상")
                );
            }
            return cb.equal(root.get("Status"), collectionStatus);
        };
    }

    public static Specification<ContractMaster> contractTransferTypeEquals(String contractTransferType) {
        return (root, query, cb) -> {
            if (!StringUtils.hasText(contractTransferType)) return null;
            // "00" = 미구분 → DB에서는 NULL 또는 빈 문자열
            if ("00".equals(contractTransferType)) {
                return cb.or(
                        cb.isNull(root.get("contractTransferType")),
                        cb.equal(root.get("contractTransferType"), "")
                );
            }
            return cb.equal(root.get("contractTransferType"), contractTransferType);
        };
    }

    public static Specification<ContractMaster> lastPaymentMonthEquals(String lastPaymentMonth) {
        return (root, query, cb) -> {
            if (!StringUtils.hasText(lastPaymentMonth)) return null;
            String norm = lastPaymentMonth.replace("-", "");
            return cb.like(root.get("lastPaymentMonth"), norm + "%");
        };
    }

    public static Specification<ContractMaster> lastPaymentMonthBetween(String from, String to) {
        return (root, query, cb) -> {
            String normFrom = from != null ? from.replace("-", "") : null;
            String normTo = to != null ? to.replace("-", "") : null;
            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(root.get("lastPaymentMonth"), normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(root.get("lastPaymentMonth"), normFrom);
            } else if (StringUtils.hasText(normTo)) {
                return cb.lessThanOrEqualTo(root.get("lastPaymentMonth"), normTo);
            }
            return null;
        };
    }

    public static Specification<ContractMaster> lastPaymentInstallmentBetween(String from, String to) {
        return (root, query, cb) -> {
            if (StringUtils.hasText(from) && StringUtils.hasText(to)) {
                return cb.between(root.get("lastPaymentInstallment"), Long.parseLong(from), Long.parseLong(to));
            } else if (StringUtils.hasText(from)) {
                return cb.greaterThanOrEqualTo(root.get("lastPaymentInstallment"), Long.parseLong(from));
            } else if (StringUtils.hasText(to)) {
                return cb.lessThanOrEqualTo(root.get("lastPaymentInstallment"), Long.parseLong(to));
            }
            return null;
        };
    }

    public static Specification<ContractMaster> productNameContains(String productName) {
        return (root, query, cb) ->
                StringUtils.hasText(productName)
                        ? cb.like(root.get("productName"), "%" + productName + "%")
                        : null;
    }

    public static Specification<ContractMaster> productGroupContains(String productCategory) {
        return (root, query, cb) ->
                StringUtils.hasText(productCategory)
                        ? cb.like(root.get("productGroup"), "%" + productCategory + "%")
                        : null;
    }

    /**
     * 계약일자의 YYYYMM 범위 필터 (미유지 화면용)
     * 예: monthFrom=202201, monthTo=202201 → 계약일자 BETWEEN '20220101' AND '20220131'
     * SUBSTRING 함수 대신 날짜 범위로 변환하여 계약일자 인덱스 활용 가능
     */
    public static Specification<ContractMaster> contractDateMonthBetween(String monthFrom, String monthTo) {
        return (root, query, cb) -> {
            String normFrom = monthFrom != null ? monthFrom.replace("-", "") : null;
            String normTo = monthTo != null ? monthTo.replace("-", "") : null;
            if (normFrom != null && normFrom.length() > 6) normFrom = normFrom.substring(0, 6);
            if (normTo != null && normTo.length() > 6) normTo = normTo.substring(0, 6);

            if (!StringUtils.hasText(normFrom) && !StringUtils.hasText(normTo)) return null;

            // YYYYMM → YYYYMM01 (월 시작일), YYYYMM31 (월 말일 이상 — 31로 고정해도 BETWEEN에서 안전)
            String dateFrom = StringUtils.hasText(normFrom) ? normFrom + "01" : null;
            String dateTo = StringUtils.hasText(normTo) ? normTo + "31" : null;

            if (dateFrom != null && dateTo != null) {
                return cb.between(root.get("contractDate"), dateFrom, dateTo);
            } else if (dateFrom != null) {
                return cb.greaterThanOrEqualTo(root.get("contractDate"), dateFrom);
            } else {
                return cb.lessThanOrEqualTo(root.get("contractDate"), dateTo);
            }
        };
    }
}
