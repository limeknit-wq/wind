package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QEmployeeQualification is a Querydsl query type for EmployeeQualification
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QEmployeeQualification extends EntityPathBase<EmployeeQualification> {

    private static final long serialVersionUID = 964462669L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QEmployeeQualification employeeQualification = new QEmployeeQualification("employeeQualification");

    public final StringPath acquisitionDate = createString("acquisitionDate");

    public final StringPath certificationAgency = createString("certificationAgency");

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath qualificationName = createString("qualificationName");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QEmployeeQualification(String variable) {
        this(EmployeeQualification.class, forVariable(variable), INITS);
    }

    public QEmployeeQualification(Path<? extends EmployeeQualification> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QEmployeeQualification(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QEmployeeQualification(PathMetadata metadata, PathInits inits) {
        this(EmployeeQualification.class, metadata, inits);
    }

    public QEmployeeQualification(Class<? extends EmployeeQualification> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
    }

}

