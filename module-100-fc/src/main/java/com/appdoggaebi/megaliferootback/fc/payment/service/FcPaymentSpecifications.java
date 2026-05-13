package com.appdoggaebi.megaliferootback.fc.payment.service;

import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPayment;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentPurpose;
import com.appdoggaebi.megaliferootback.fc.payment.domain.FcPaymentStatus;
import org.springframework.data.jpa.domain.Specification;

public final class FcPaymentSpecifications {

    private FcPaymentSpecifications() {}

    public static Specification<FcPayment> ownedBy(String employeeCode) {
        return (root, q, cb) -> cb.equal(root.get("employeeCode"), employeeCode);
    }

    public static Specification<FcPayment> purposeEquals(FcPaymentPurpose purpose) {
        return (root, q, cb) -> purpose == null ? cb.conjunction() : cb.equal(root.get("purpose"), purpose);
    }

    public static Specification<FcPayment> statusEquals(FcPaymentStatus status) {
        return (root, q, cb) -> status == null ? cb.conjunction() : cb.equal(root.get("status"), status);
    }
}
