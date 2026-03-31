package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QBranch is a Querydsl query type for Branch
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QBranch extends EntityPathBase<Branch> {

    private static final long serialVersionUID = -207240010L;

    public static final QBranch branch = new QBranch("branch");

    public final StringPath branchCode = createString("branchCode");

    public final StringPath branchName = createString("branchName");

    public final StringPath customerCode = createString("customerCode");

    public final StringPath detailAddress = createString("detailAddress");

    public final StringPath fax = createString("fax");

    public final StringPath manager1 = createString("manager1");

    public final StringPath manager2 = createString("manager2");

    public final StringPath manager3 = createString("manager3");

    public final StringPath operationEndDate = createString("operationEndDate");

    public final StringPath operationStartDate = createString("operationStartDate");

    public final StringPath phoneNumber = createString("phoneNumber");

    public final StringPath recruitingEmployee = createString("recruitingEmployee");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final StringPath serialNumber = createString("serialNumber");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath zipCode = createString("zipCode");

    public QBranch(String variable) {
        super(Branch.class, forVariable(variable));
    }

    public QBranch(Path<? extends Branch> path) {
        super(path.getType(), path.getMetadata());
    }

    public QBranch(PathMetadata metadata) {
        super(Branch.class, metadata);
    }

}

