package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QEmployeeCareer is a Querydsl query type for EmployeeCareer
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QEmployeeCareer extends EntityPathBase<EmployeeCareer> {

    private static final long serialVersionUID = 830204640L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QEmployeeCareer employeeCareer = new QEmployeeCareer("employeeCareer");

    public final StringPath department = createString("department");

    public final StringPath duties = createString("duties");

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath position = createString("position");

    public final QEmployee registrar;

    public final StringPath remarks = createString("remarks");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath workEndDate = createString("workEndDate");

    public final StringPath workplaceName = createString("workplaceName");

    public final StringPath workStartDate = createString("workStartDate");

    public QEmployeeCareer(String variable) {
        this(EmployeeCareer.class, forVariable(variable), INITS);
    }

    public QEmployeeCareer(Path<? extends EmployeeCareer> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QEmployeeCareer(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QEmployeeCareer(PathMetadata metadata, PathInits inits) {
        this(EmployeeCareer.class, metadata, inits);
    }

    public QEmployeeCareer(Class<? extends EmployeeCareer> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
        this.registrar = inits.isInitialized("registrar") ? new QEmployee(forProperty("registrar"), inits.get("registrar")) : null;
    }

}

