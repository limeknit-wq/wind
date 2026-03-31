package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QMaintenanceCommissionRule2 is a Querydsl query type for MaintenanceCommissionRule2
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QMaintenanceCommissionRule2 extends EntityPathBase<MaintenanceCommissionRule2> {

    private static final long serialVersionUID = -816816116L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QMaintenanceCommissionRule2 maintenanceCommissionRule2 = new QMaintenanceCommissionRule2("maintenanceCommissionRule2");

    public final NumberPath<Integer> advancePaymentMonth = createNumber("advancePaymentMonth", Integer.class);

    public final StringPath branch = createString("branch");

    public final QBranch branchEntity;

    public final StringPath category = createString("category");

    public final NumberPath<java.math.BigDecimal> collectionTransfer = createNumber("collectionTransfer", java.math.BigDecimal.class);

    public final StringPath endDate = createString("endDate");

    public final StringPath endType = createString("endType");

    public final NumberPath<java.math.BigDecimal> firstCommissionRate = createNumber("firstCommissionRate", java.math.BigDecimal.class);

    public final StringPath firstPaymentCriteria = createString("firstPaymentCriteria");

    public final StringPath headquarters = createString("headquarters");

    public final QHeadquarters headquartersEntity;

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final QInsuranceCompanyCode insuranceCompanyCodeEntity;

    public final StringPath insuranceCompanyType = createString("insuranceCompanyType");

    public final StringPath insuranceGuarantee = createString("insuranceGuarantee");

    public final NumberPath<java.math.BigDecimal> overdue = createNumber("overdue", java.math.BigDecimal.class);

    public final StringPath paymentCriteria = createString("paymentCriteria");

    public final StringPath paymentCycle = createString("paymentCycle");

    public final NumberPath<Integer> paymentEnd = createNumber("paymentEnd", Integer.class);

    public final NumberPath<Integer> paymentStart = createNumber("paymentStart", Integer.class);

    public final NumberPath<java.math.BigDecimal> payRate01 = createNumber("payRate01", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate02 = createNumber("payRate02", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate03 = createNumber("payRate03", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate04 = createNumber("payRate04", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate05 = createNumber("payRate05", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate06 = createNumber("payRate06", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate07 = createNumber("payRate07", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate08 = createNumber("payRate08", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate09 = createNumber("payRate09", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate10 = createNumber("payRate10", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate11 = createNumber("payRate11", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate12 = createNumber("payRate12", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate13 = createNumber("payRate13", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate14 = createNumber("payRate14", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate15 = createNumber("payRate15", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate16 = createNumber("payRate16", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate17 = createNumber("payRate17", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate18 = createNumber("payRate18", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate19 = createNumber("payRate19", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate20 = createNumber("payRate20", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate21 = createNumber("payRate21", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate22 = createNumber("payRate22", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate23 = createNumber("payRate23", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate24 = createNumber("payRate24", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate25 = createNumber("payRate25", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate26 = createNumber("payRate26", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate27 = createNumber("payRate27", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate28 = createNumber("payRate28", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate29 = createNumber("payRate29", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate30 = createNumber("payRate30", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate31 = createNumber("payRate31", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate32 = createNumber("payRate32", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate33 = createNumber("payRate33", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate34 = createNumber("payRate34", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate35 = createNumber("payRate35", java.math.BigDecimal.class);

    public final NumberPath<java.math.BigDecimal> payRate36 = createNumber("payRate36", java.math.BigDecimal.class);

    public final StringPath productCode = createString("productCode");

    public final StringPath productName = createString("productName");

    public final StringPath productType = createString("productType");

    public final StringPath registrar = createString("registrar");

    public final NumberPath<Integer> seq = createNumber("seq", Integer.class);

    public final StringPath startDate = createString("startDate");

    public final StringPath subBranch = createString("subBranch");

    public final QSubBranch subBranchEntity;

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final NumberPath<Integer> totalPaymentInstallment = createNumber("totalPaymentInstallment", Integer.class);

    public final NumberPath<java.math.BigDecimal> totalPaymentRate = createNumber("totalPaymentRate", java.math.BigDecimal.class);

    public QMaintenanceCommissionRule2(String variable) {
        this(MaintenanceCommissionRule2.class, forVariable(variable), INITS);
    }

    public QMaintenanceCommissionRule2(Path<? extends MaintenanceCommissionRule2> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QMaintenanceCommissionRule2(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QMaintenanceCommissionRule2(PathMetadata metadata, PathInits inits) {
        this(MaintenanceCommissionRule2.class, metadata, inits);
    }

    public QMaintenanceCommissionRule2(Class<? extends MaintenanceCommissionRule2> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.branchEntity = inits.isInitialized("branchEntity") ? new QBranch(forProperty("branchEntity")) : null;
        this.headquartersEntity = inits.isInitialized("headquartersEntity") ? new QHeadquarters(forProperty("headquartersEntity")) : null;
        this.insuranceCompanyCodeEntity = inits.isInitialized("insuranceCompanyCodeEntity") ? new QInsuranceCompanyCode(forProperty("insuranceCompanyCodeEntity")) : null;
        this.subBranchEntity = inits.isInitialized("subBranchEntity") ? new QSubBranch(forProperty("subBranchEntity")) : null;
    }

}

