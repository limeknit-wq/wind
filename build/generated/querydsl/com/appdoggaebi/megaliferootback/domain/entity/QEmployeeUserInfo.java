package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QEmployeeUserInfo is a Querydsl query type for EmployeeUserInfo
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QEmployeeUserInfo extends EntityPathBase<EmployeeUserInfo> {

    private static final long serialVersionUID = -1297253893L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QEmployeeUserInfo employeeUserInfo = new QEmployeeUserInfo("employeeUserInfo");

    public final StringPath cancellationDate = createString("cancellationDate");

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath endDate = createString("endDate");

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final QEmployee registrar;

    public final StringPath registrationCode = createString("registrationCode");

    public final StringPath registrationDate = createString("registrationDate");

    public final StringPath remarks = createString("remarks");

    public final NumberPath<Long> serialNumber = createNumber("serialNumber", Long.class);

    public final StringPath startDate = createString("startDate");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QEmployeeUserInfo(String variable) {
        this(EmployeeUserInfo.class, forVariable(variable), INITS);
    }

    public QEmployeeUserInfo(Path<? extends EmployeeUserInfo> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QEmployeeUserInfo(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QEmployeeUserInfo(PathMetadata metadata, PathInits inits) {
        this(EmployeeUserInfo.class, metadata, inits);
    }

    public QEmployeeUserInfo(Class<? extends EmployeeUserInfo> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
        this.registrar = inits.isInitialized("registrar") ? new QEmployee(forProperty("registrar"), inits.get("registrar")) : null;
    }

}

