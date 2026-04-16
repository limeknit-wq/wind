package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
import jakarta.persistence.criteria.Expression;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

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
            Expression<String> normalizedDate = cb.function("REPLACE", String.class,
                    root.get("DateValue"), cb.literal("-"), cb.literal(""));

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
}
