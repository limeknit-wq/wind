package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;


/**
 * QSubBranch is a Querydsl query type for SubBranch
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QSubBranch extends EntityPathBase<SubBranch> {

    private static final long serialVersionUID = -2106050450L;

    public static final QSubBranch subBranch = new QSubBranch("subBranch");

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

    public final StringPath subBranchCode = createString("subBranchCode");

    public final StringPath subBranchName = createString("subBranchName");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath zipCode = createString("zipCode");

    public QSubBranch(String variable) {
        super(SubBranch.class, forVariable(variable));
    }

    public QSubBranch(Path<? extends SubBranch> path) {
        super(path.getType(), path.getMetadata());
    }

    public QSubBranch(PathMetadata metadata) {
        super(SubBranch.class, metadata);
    }

}

