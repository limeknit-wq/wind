package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QEmployeeFamily is a Querydsl query type for EmployeeFamily
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QEmployeeFamily extends EntityPathBase<EmployeeFamily> {

    private static final long serialVersionUID = 915947206L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QEmployeeFamily employeeFamily = new QEmployeeFamily("employeeFamily");

    public final StringPath birthDate = createString("birthDate");

    public final StringPath birthdayType = createString("birthdayType");

    public final StringPath cohabitationType = createString("cohabitationType");

    public final StringPath education = createString("education");

    public final QEmployee employee;

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath name = createString("name");

    public final StringPath occupation = createString("occupation");

    public final QEmployee registrar;

    public final StringPath relationship = createString("relationship");

    public final StringPath remarks = createString("remarks");

    public final StringPath residentNumber = createString("residentNumber");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public QEmployeeFamily(String variable) {
        this(EmployeeFamily.class, forVariable(variable), INITS);
    }

    public QEmployeeFamily(Path<? extends EmployeeFamily> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QEmployeeFamily(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QEmployeeFamily(PathMetadata metadata, PathInits inits) {
        this(EmployeeFamily.class, metadata, inits);
    }

    public QEmployeeFamily(Class<? extends EmployeeFamily> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.employee = inits.isInitialized("employee") ? new QEmployee(forProperty("employee"), inits.get("employee")) : null;
        this.registrar = inits.isInitialized("registrar") ? new QEmployee(forProperty("registrar"), inits.get("registrar")) : null;
    }

}

