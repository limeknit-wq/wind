package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMasterGa;
import jakarta.persistence.criteria.Expression;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.Collection;

public class ContractMasterGaSpecification {

    private ContractMasterGaSpecification() {
    }

    /**
     * 조직 필터: 모집사원코드가 주어진 사원코드 목록에 포함되는 계약 조회
     */
    public static Specification<ContractMasterGa> recruitEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("recruitEmployeeCode").in(employeeCodes)
                        : null;
    }

    /**
     * 조직 필터: 수금사원코드가 주어진 사원코드 목록에 포함되는 계약 조회
     */
    public static Specification<ContractMasterGa> collectionEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("collectionEmployeeCode").in(employeeCodes)
                        : null;
    }

    /**
     * 조직 필터: 모집사원코드 OR 수금사원코드가 주어진 사원코드 목록에 포함
     */
    public static Specification<ContractMasterGa> orgEmployeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) -> {
            if (employeeCodes == null || employeeCodes.isEmpty()) return null;
            return cb.or(
                    root.get("recruitEmployeeCode").in(employeeCodes),
                    root.get("collectionEmployeeCode").in(employeeCodes)
            );
        };
    }

    public static Specification<ContractMasterGa> policyNumberEquals(String policyNumber) {
        return (root, query, cb) ->
                StringUtils.hasText(policyNumber)
                        ? cb.equal(root.get("policyNumber"), policyNumber)
                        : null;
    }

    public static Specification<ContractMasterGa> contractDateBetween(String contractDateFrom, String contractDateTo) {
        return (root, query, cb) -> {
            // 날짜 포맷 정규화: YYYY-MM-DD → YYYYMMDD (DB에 YYYYMMDD/YYYY-MM-DD 혼재 대응)
            String normFrom = contractDateFrom != null ? contractDateFrom.replace("-", "") : null;
            String normTo = contractDateTo != null ? contractDateTo.replace("-", "") : null;
            Expression<String> normalizedDate = cb.function("REPLACE", String.class,
                    root.get("contractDate"), cb.literal("-"), cb.literal(""));

            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(normalizedDate, normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(normalizedDate, normFrom);
            } else if (StringUtils.hasText(normTo)) {
                return cb.lessThanOrEqualTo(normalizedDate, normTo);
            }
            return null;
        };
    }

    public static Specification<ContractMasterGa> contractStatusEquals(String contractStatus) {
        return (root, query, cb) ->
                StringUtils.hasText(contractStatus)
                        ? cb.equal(root.get("contractStatus"), contractStatus)
                        : null;
    }

    public static Specification<ContractMasterGa> contractorContains(String contractor) {
        return (root, query, cb) ->
                StringUtils.hasText(contractor)
                        ? cb.like(root.get("contractor"), "%" + contractor + "%")
                        : null;
    }

    public static Specification<ContractMasterGa> insuredContains(String insured) {
        return (root, query, cb) ->
                StringUtils.hasText(insured)
                        ? cb.like(root.get("insured"), "%" + insured + "%")
                        : null;
    }

    public static Specification<ContractMasterGa> recruitEmployeeCodeEquals(String recruitEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(recruitEmployeeCode)
                        ? cb.equal(root.get("recruitEmployeeCode"), recruitEmployeeCode)
                        : null;
    }

    public static Specification<ContractMasterGa> collectionEmployeeCodeEquals(String collectionEmployeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(collectionEmployeeCode)
                        ? cb.equal(root.get("collectionEmployeeCode"), collectionEmployeeCode)
                        : null;
    }

    public static Specification<ContractMasterGa> contractTypeEquals(String contractType) {
        return (root, query, cb) ->
                StringUtils.hasText(contractType)
                        ? cb.equal(root.get("contractType"), contractType)
                        : null;
    }

    public static Specification<ContractMasterGa> partnerCompanyEquals(String partnerCompany) {
        return (root, query, cb) ->
                StringUtils.hasText(partnerCompany)
                        ? cb.equal(root.get("partnerCompany"), partnerCompany)
                        : null;
    }

    public static Specification<ContractMasterGa> insuranceTypeCodeEquals(String insuranceTypeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(insuranceTypeCode)
                        ? cb.equal(root.get("insuranceTypeCode"), insuranceTypeCode)
                        : null;
    }

    public static Specification<ContractMasterGa> productCategoryEquals(String productCategory) {
        return (root, query, cb) ->
                StringUtils.hasText(productCategory)
                        ? cb.equal(root.get("productCategory"), productCategory)
                        : null;
    }

    public static Specification<ContractMasterGa> paymentMethodEquals(String paymentMethod) {
        return (root, query, cb) ->
                StringUtils.hasText(paymentMethod)
                        ? cb.equal(root.get("paymentMethod"), paymentMethod)
                        : null;
    }
}
