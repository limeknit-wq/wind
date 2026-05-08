package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.Collection;

public class ContractSGMasterSpecification {

    private ContractSGMasterSpecification() {
    }

    public static Specification<ContractSGMaster> insuranceCompanyCodeEquals(String insuranceCompanyCode) {
        return (root, query, cb) ->
                StringUtils.hasText(insuranceCompanyCode)
                        ? cb.equal(root.get("insuranceCompanyCode"), insuranceCompanyCode)
                        : null;
    }

    public static Specification<ContractSGMaster> policyNumberEquals(String policyNumber) {
        return (root, query, cb) ->
                StringUtils.hasText(policyNumber)
                        ? cb.equal(root.get("policyNumber"), policyNumber)
                        : null;
    }

    public static Specification<ContractSGMaster> contractorNameContains(String contractorName) {
        return (root, query, cb) ->
                StringUtils.hasText(contractorName)
                        ? cb.like(root.get("contractorName"), "%" + contractorName + "%")
                        : null;
    }

    public static Specification<ContractSGMaster> contractStatusEquals(String contractStatus) {
        return (root, query, cb) ->
                StringUtils.hasText(contractStatus)
                        ? cb.equal(root.get("contractStatus"), contractStatus)
                        : null;
    }

    public static Specification<ContractSGMaster> dateValueEquals(String dateValue) {
        return (root, query, cb) ->
                StringUtils.hasText(dateValue)
                        ? cb.equal(root.get("DateValue"), dateValue)
                        : null;
    }

    public static Specification<ContractSGMaster> dateValueBetween(String dateFrom, String dateTo) {
        return (root, query, cb) -> {
            String normFrom = dateFrom != null ? dateFrom.replace("-", "") : null;
            String normTo = dateTo != null ? dateTo.replace("-", "") : null;

            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(root.get("DateValue"), normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(root.get("DateValue"), normFrom);
            } else if (StringUtils.hasText(normTo)) {
                return cb.lessThanOrEqualTo(root.get("DateValue"), normTo);
            }
            return null;
        };
    }

    /** 최종월도 (colUnnamed) LIKE 필터 — 202201 → LIKE '202201%' */
    public static Specification<ContractSGMaster> lastPaymentMonthEquals(String lastPaymentMonth) {
        return (root, query, cb) -> {
            if (!StringUtils.hasText(lastPaymentMonth)) return null;
            String norm = lastPaymentMonth.replace("-", "");
            return cb.like(root.get("colUnnamed"), norm + "%");
        };
    }

    /** 생손보구분: life → ISR1%, nonlife → ISR2% */
    public static Specification<ContractSGMaster> insuranceTypeLike(String insuranceTypeCode) {
        return (root, query, cb) -> {
            if (!StringUtils.hasText(insuranceTypeCode)) return null;
            if ("life".equals(insuranceTypeCode)) {
                return cb.like(root.get("insuranceCompanyCode"), "ISR1%");
            } else if ("nonlife".equals(insuranceTypeCode)) {
                return cb.like(root.get("insuranceCompanyCode"), "ISR2%");
            }
            return null;
        };
    }

    /** 수금인사번 (colUnnamed4) 일치 */
    public static Specification<ContractSGMaster> collectionEmployeeCodeEquals(String code) {
        return (root, query, cb) ->
                StringUtils.hasText(code) ? cb.equal(root.get("colUnnamed4"), code) : null;
    }

    /** 모집인사번 (colUnnamed3) 일치 */
    public static Specification<ContractSGMaster> recruitEmployeeCodeEquals(String code) {
        return (root, query, cb) ->
                StringUtils.hasText(code) ? cb.equal(root.get("colUnnamed3"), code) : null;
    }

    /** 수금인사번 (colUnnamed4) IN — 조직필터용 */
    public static Specification<ContractSGMaster> collectionEmployeeCodeIn(Collection<String> codes) {
        return (root, query, cb) ->
                codes != null && !codes.isEmpty() ? root.get("colUnnamed4").in(codes) : null;
    }

    /** 모집인사번 (colUnnamed3) IN — 조직필터용 */
    public static Specification<ContractSGMaster> recruitEmployeeCodeIn(Collection<String> codes) {
        return (root, query, cb) ->
                codes != null && !codes.isEmpty() ? root.get("colUnnamed3").in(codes) : null;
    }
}
