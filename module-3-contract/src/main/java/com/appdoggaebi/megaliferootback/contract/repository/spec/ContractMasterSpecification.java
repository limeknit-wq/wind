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
                        ? cb.or(cb.equal(root.get("contractType"), contractType),
                                cb.isNull(root.get("contractType")))
                        : null;
    }

    public static Specification<ContractMaster> insuranceTypeCodeEquals(String insuranceTypeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(insuranceTypeCode)
                        ? cb.equal(root.get("insuranceTypeCode"), insuranceTypeCode)
                        : null;
    }

    public static Specification<ContractMaster> productGroupEquals(String productGroup) {
        return (root, query, cb) ->
                StringUtils.hasText(productGroup)
                        ? cb.equal(root.get("productGroup"), productGroup)
                        : null;
    }

    public static Specification<ContractMaster> collectionStatusEquals(String collectionStatus) {
        return (root, query, cb) ->
                StringUtils.hasText(collectionStatus)
                        ? cb.equal(root.get("Status"), collectionStatus)
                        : null;
    }

    public static Specification<ContractMaster> contractTransferTypeEquals(String contractTransferType) {
        return (root, query, cb) ->
                StringUtils.hasText(contractTransferType)
                        ? cb.equal(root.get("contractTransferType"), contractTransferType)
                        : null;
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
     * 계약상세상태='06'(반송) AND 계약상태_원수사='미결'인 건 제외
     * MegaNet 신계약 마감조회에서 실질 무효(반송+미결) 건을 제외하는 필터
     */
    public static Specification<ContractMaster> excludeUnresolvedReturn() {
        return (root, query, cb) ->
                cb.not(cb.and(
                        cb.equal(cb.trim(root.get("contractDetailStatus")), "06"),
                        cb.equal(cb.trim(root.get("contractStatusInsurer")), "미결")
                ));
    }

    /**
     * 계약상태_원수사가 빈값('')이고 계약상세상태='01'(미결)인 건 제외
     * MegaNet 계약현황(본사) 조회에서 원수사 미응답 미결 건을 제외하는 필터
     */
    public static Specification<ContractMaster> excludeUnresolvedPending() {
        return (root, query, cb) ->
                cb.not(cb.and(
                        cb.equal(cb.trim(root.get("contractDetailStatus")), "01"),
                        cb.or(
                                cb.isNull(root.get("contractStatusInsurer")),
                                cb.equal(cb.trim(root.get("contractStatusInsurer")), "")
                        )
                ));
    }

    /**
     * 계약일자의 YYYYMM 부분으로 범위 필터 (미유지 화면용)
     * 예: monthFrom=202201, monthTo=202201 → 계약일자가 2022년 1월인 계약만 조회
     */
    public static Specification<ContractMaster> contractDateMonthBetween(String monthFrom, String monthTo) {
        return (root, query, cb) -> {
            String normFrom = monthFrom != null ? monthFrom.replace("-", "") : null;
            String normTo = monthTo != null ? monthTo.replace("-", "") : null;
            if (normFrom != null && normFrom.length() > 6) normFrom = normFrom.substring(0, 6);
            if (normTo != null && normTo.length() > 6) normTo = normTo.substring(0, 6);

            if (!StringUtils.hasText(normFrom) && !StringUtils.hasText(normTo)) return null;

            Expression<String> contractDateMonth = cb.substring(root.get("contractDate"), 1, 6);

            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(contractDateMonth, normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(contractDateMonth, normFrom);
            } else {
                return cb.lessThanOrEqualTo(contractDateMonth, normTo);
            }
        };
    }
}
