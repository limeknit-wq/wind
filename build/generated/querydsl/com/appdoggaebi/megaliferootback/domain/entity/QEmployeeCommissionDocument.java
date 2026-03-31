package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QEmployeeCommissionDocument is a Querydsl query type for EmployeeCommissionDocument
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QEmployeeCommissionDocument extends EntityPathBase<EmployeeCommissionDocument> {

    private static final long serialVersionUID = -320178296L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QEmployeeCommissionDocument employeeCommissionDocument = new QEmployeeCommissionDocument("employeeCommissionDocument");

    public final StringPath description = createString("description");

    public final StringPath fileCategory = createString("fileCategory");

    public final StringPath fileName = createString("fileName");

    public final NumberPath<Integer> fileSize = createNumber("fileSize", Integer.class);

    public final StringPath fileType = createString("fileType");

    public final StringPath folder = createString("folder");

    public final QInsuranceCompanyCode insuranceCompanyCode;

    public final StringPath registrar = createString("registrar");

    public final DateTimePath<java.time.LocalDateTime> registrationDate = createDateTime("registrationDate", java.time.LocalDateTime.class);

    public final StringPath registrationType = createString("registrationType");

    public final NumberPath<Integer> serialNumber = createNumber("serialNumber", Integer.class);

    public final StringPath title = createString("title");

    public QEmployeeCommissionDocument(String variable) {
        this(EmployeeCommissionDocument.class, forVariable(variable), INITS);
    }

    public QEmployeeCommissionDocument(Path<? extends EmployeeCommissionDocument> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QEmployeeCommissionDocument(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QEmployeeCommissionDocument(PathMetadata metadata, PathInits inits) {
        this(EmployeeCommissionDocument.class, metadata, inits);
    }

    public QEmployeeCommissionDocument(Class<? extends EmployeeCommissionDocument> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.insuranceCompanyCode = inits.isInitialized("insuranceCompanyCode") ? new QInsuranceCompanyCode(forProperty("insuranceCompanyCode")) : null;
    }

}

