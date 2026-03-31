package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QIncomeExtractionPattern is a Querydsl query type for IncomeExtractionPattern
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QIncomeExtractionPattern extends EntityPathBase<IncomeExtractionPattern> {

    private static final long serialVersionUID = 785134188L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QIncomeExtractionPattern incomeExtractionPattern = new QIncomeExtractionPattern("incomeExtractionPattern");

    public final StringPath companyCode = createString("companyCode");

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath excel = createString("excel");

    public final StringPath excelItemName = createString("excelItemName");

    public final StringPath income = createString("income");

    public final QInsuranceCompanyCode insuranceCompany;

    public final StringPath insuranceCompanyCode = createString("insuranceCompanyCode");

    public final StringPath itemName = createString("itemName");

    public final DateTimePath<java.time.LocalDateTime> lastWorkDate = createDateTime("lastWorkDate", java.time.LocalDateTime.class);

    public final StringPath tableName = createString("tableName");

    public final StringPath worker = createString("worker");

    public QIncomeExtractionPattern(String variable) {
        this(IncomeExtractionPattern.class, forVariable(variable), INITS);
    }

    public QIncomeExtractionPattern(Path<? extends IncomeExtractionPattern> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QIncomeExtractionPattern(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QIncomeExtractionPattern(PathMetadata metadata, PathInits inits) {
        this(IncomeExtractionPattern.class, metadata, inits);
    }

    public QIncomeExtractionPattern(Class<? extends IncomeExtractionPattern> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.insuranceCompany = inits.isInitialized("insuranceCompany") ? new QInsuranceCompanyCode(forProperty("insuranceCompany")) : null;
    }

}

