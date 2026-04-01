package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractSGMaster;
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
            if (StringUtils.hasText(dateFrom) && StringUtils.hasText(dateTo)) {
                return cb.between(root.get("DateValue"), dateFrom, dateTo);
            } else if (StringUtils.hasText(dateFrom)) {
                return cb.greaterThanOrEqualTo(root.get("DateValue"), dateFrom);
            } else if (StringUtils.hasText(dateTo)) {
                return cb.lessThanOrEqualTo(root.get("DateValue"), dateTo);
            }
            return null;
        };
    }
}
