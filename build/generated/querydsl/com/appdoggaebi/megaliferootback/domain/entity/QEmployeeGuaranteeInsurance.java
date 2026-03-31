package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QEmployeeGuaranteeInsurance is a Querydsl query type for EmployeeGuaranteeInsurance
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QEmployeeGuaranteeInsurance extends EntityPathBase<EmployeeGuaranteeInsurance> {

    private static final long serialVersionUID = 311476628L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QEmployeeGuaranteeInsurance employeeGuaranteeInsurance = new QEmployeeGuaranteeInsurance("employeeGuaranteeInsurance");

    public final NumberPath<Double> applicationRate = createNumber("applicationRate", Double.class);

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath endDate = createString("endDate");

    public final StringPath guaranteeInsuranceType = createString("guaranteeInsuranceType");

    public final NumberPath<Integer> insuranceAmount = createNumber("insuranceAmount", Integer.class);

    public final StringPath policyNumber = createString("policyNumber");

    public final QEmployee registrar;

    public final StringPath remarks = createString("remarks");

    public final StringPath renewalDate = createString("renewalDate");

    public final StringPath startDate = createString("startDate");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QEmployeeGuaranteeInsurance(String variable) {
        this(EmployeeGuaranteeInsurance.class, forVariable(variable), INITS);
    }

    public QEmployeeGuaranteeInsurance(Path<? extends EmployeeGuaranteeInsurance> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QEmployeeGuaranteeInsurance(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QEmployeeGuaranteeInsurance(PathMetadata metadata, PathInits inits) {
        this(EmployeeGuaranteeInsurance.class, metadata, inits);
    }

    public QEmployeeGuaranteeInsurance(Class<? extends EmployeeGuaranteeInsurance> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
        this.registrar = inits.isInitialized("registrar") ? new QEmployee(forProperty("registrar"), inits.get("registrar")) : null;
    }

}

