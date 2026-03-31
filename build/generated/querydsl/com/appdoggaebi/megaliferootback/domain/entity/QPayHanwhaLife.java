package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QPayHanwhaLife is a Querydsl query type for PayHanwhaLife
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QPayHanwhaLife extends EntityPathBase<PayHanwhaLife> {

    private static final long serialVersionUID = -1463107637L;

    public static final QPayHanwhaLife payHanwhaLife = new QPayHanwhaLife("payHanwhaLife");

    public final NumberPath<Long> advancePaymentRefund = createNumber("advancePaymentRefund", Long.class);

    public final StringPath category = createString("category");

    public final StringPath closingDate = createString("closingDate");

    public final StringPath collectionEmployee = createString("collectionEmployee");

    public final StringPath contractCode = createString("contractCode");

    public final StringPath contractDate = createString("contractDate");

    public final StringPath contractorName = createString("contractorName");

    public final NumberPath<Long> convertedInsurancePremium = createNumber("convertedInsurancePremium", Long.class);

    public final StringPath detailCategory = createString("detailCategory");

    public final StringPath firstType = createString("firstType");

    public final NumberPath<Long> firstYearFyc = createNumber("firstYearFyc", Long.class);

    public final NumberPath<Long> firstYearRecruit = createNumber("firstYearRecruit", Long.class);

    public final NumberPath<Long> gradeGb = createNumber("gradeGb", Long.class);

    public final NumberPath<Long> insurancePremium = createNumber("insurancePremium", Long.class);

    public final StringPath lastPaymentDate = createString("lastPaymentDate");

    public final NumberPath<Long> maintenancePb1 = createNumber("maintenancePb1", Long.class);

    public final NumberPath<Long> maintenancePb2 = createNumber("maintenancePb2", Long.class);

    public final NumberPath<Long> operationOfficeRevival = createNumber("operationOfficeRevival", Long.class);

    public final StringPath organizationName = createString("organizationName");

    public final NumberPath<Integer> paymentInstallment = createNumber("paymentInstallment", Integer.class);

    public final StringPath paymentMethod = createString("paymentMethod");

    public final StringPath policyNumber = createString("policyNumber");

    public final NumberPath<Long> productivityPdb = createNumber("productivityPdb", Long.class);

    public final NumberPath<Long> productivityPdbRefund = createNumber("productivityPdbRefund", Long.class);

    public final StringPath productName = createString("productName");

    public final StringPath recruitEmployee = createString("recruitEmployee");

    public final NumberPath<Long> refundRevival = createNumber("refundRevival", Long.class);

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath status = createString("status");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QPayHanwhaLife(String variable) {
        super(PayHanwhaLife.class, forVariable(variable));
    }

    public QPayHanwhaLife(Path<? extends PayHanwhaLife> path) {
        super(path.getType(), path.getMetadata());
    }

    public QPayHanwhaLife(PathMetadata metadata) {
        super(PayHanwhaLife.class, metadata);
    }

}

