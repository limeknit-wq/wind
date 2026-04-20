package com.appdoggaebi.megaliferootback.contract.repository.spec;

import com.appdoggaebi.megaliferootback.common.domain.entity.InsuranceProductBGSNameHOSMR;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.Collection;

public class InsuranceProductBGSNameHOSMRSpecification {

    private InsuranceProductBGSNameHOSMRSpecification() {
    }

    public static Specification<InsuranceProductBGSNameHOSMR> requestDateBetween(String startDate, String endDate) {
        return (root, query, cb) -> {
            String normFrom = startDate != null ? startDate.replace("-", "") : null;
            String normTo = endDate != null ? endDate.replace("-", "") : null;
            if (StringUtils.hasText(normFrom) && StringUtils.hasText(normTo)) {
                return cb.between(root.get("requestDate"), normFrom, normTo);
            } else if (StringUtils.hasText(normFrom)) {
                return cb.greaterThanOrEqualTo(root.get("requestDate"), normFrom);
            } else if (StringUtils.hasText(normTo)) {
                return cb.lessThanOrEqualTo(root.get("requestDate"), normTo);
            }
            return null;
        };
    }

    public static Specification<InsuranceProductBGSNameHOSMR> insuranceCompanyCodeEquals(String code) {
        return (root, query, cb) ->
                StringUtils.hasText(code) ? cb.equal(root.get("insuranceCompanyCode"), code) : null;
    }

    public static Specification<InsuranceProductBGSNameHOSMR> contractorContains(String contractor) {
        return (root, query, cb) ->
                StringUtils.hasText(contractor) ? cb.like(root.get("contractor"), "%" + contractor + "%") : null;
    }

    public static Specification<InsuranceProductBGSNameHOSMR> insuranceProductContains(String productName) {
        return (root, query, cb) ->
                StringUtils.hasText(productName) ? cb.like(root.get("insuranceProduct"), "%" + productName + "%") : null;
    }

    public static Specification<InsuranceProductBGSNameHOSMR> employeeCodeIn(Collection<String> employeeCodes) {
        return (root, query, cb) ->
                employeeCodes != null && !employeeCodes.isEmpty()
                        ? root.get("EmployeeCode").in(employeeCodes)
                        : null;
    }

    public static Specification<InsuranceProductBGSNameHOSMR> employeeCodeEquals(String employeeCode) {
        return (root, query, cb) ->
                StringUtils.hasText(employeeCode) ? cb.equal(root.get("EmployeeCode"), employeeCode) : null;
    }

    /**
     * MegaNet은 보험상품이 NULL인 레코드를 조회 결과에서 제외한다.
     * (보험상품비교설명확인서_목록에 미완성 데이터가 있을 수 있으므로)
     */
    public static Specification<InsuranceProductBGSNameHOSMR> insuranceProductNotNull() {
        return (root, query, cb) -> cb.isNotNull(root.get("insuranceProduct"));
    }
}
