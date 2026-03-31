package com.appdoggaebi.megaliferootback.domain.entity;

import static com.querydsl.core.types.PathMetadataFactory.*;

import com.querydsl.core.types.dsl.*;

import com.querydsl.core.types.PathMetadata;
import javax.annotation.processing.Generated;
import com.querydsl.core.types.Path;
import com.querydsl.core.types.dsl.PathInits;


/**
 * QEmployee is a Querydsl query type for Employee
 */
@Generated("com.querydsl.codegen.DefaultEntitySerializer")
public class QEmployee extends EntityPathBase<Employee> {

    private static final long serialVersionUID = -370274110L;

    private static final PathInits INITS = PathInits.DIRECT2;

    public static final QEmployee employee = new QEmployee("employee");

    public final StringPath accountNumber = createString("accountNumber");

    public final NumberPath<Integer> accumulationGrade = createNumber("accumulationGrade", Integer.class);

    public final NumberPath<Integer> accumulationRate = createNumber("accumulationRate", Integer.class);

    public final StringPath authorityChanger = createString("authorityChanger");

    public final NumberPath<Integer> autoGrade = createNumber("autoGrade", Integer.class);

    public final StringPath bankCode = createString("bankCode");

    public final StringPath birthday = createString("birthday");

    public final StringPath birthdayType = createString("birthdayType");

    public final StringPath careerType = createString("careerType");

    public final StringPath commissionAuthority = createString("commissionAuthority");

    public final StringPath commissionDate = createString("commissionDate");

    public final NumberPath<Integer> commissionGrade = createNumber("commissionGrade", Integer.class);

    public final QCommissionPositionCode commissionPositionCode;

    public final StringPath dismissalDate = createString("dismissalDate");

    public final StringPath email = createString("email");

    public final StringPath employeeCode = createString("employeeCode");

    public final StringPath employeeName = createString("employeeName");

    public final StringPath employeeType = createString("employeeType");

    public final StringPath employmentType = createString("employmentType");

    public final StringPath englishName = createString("englishName");

    public final StringPath financialGuarantee = createString("financialGuarantee");

    public final NumberPath<Integer> generalGrade = createNumber("generalGrade", Integer.class);

    public final StringPath homeDetailAddress = createString("homeDetailAddress");

    public final StringPath homePhone = createString("homePhone");

    public final StringPath homeZipAddress = createString("homeZipAddress");

    public final StringPath homeZipCode = createString("homeZipCode");

    public final StringPath individualAuthority = createString("individualAuthority");

    public final StringPath joinDate = createString("joinDate");

    public final StringPath lifeInsuranceCancellationDate = createString("lifeInsuranceCancellationDate");

    public final StringPath lifeInsuranceCompany = createString("lifeInsuranceCompany");

    public final StringPath lifeInsuranceQualification = createString("lifeInsuranceQualification");

    public final StringPath lifeInsuranceRegistrationDate = createString("lifeInsuranceRegistrationDate");

    public final StringPath linkedEmployeeCode = createString("linkedEmployeeCode");

    public final StringPath loginYn = createString("loginYn");

    public final NumberPath<Integer> maintenanceGrade = createNumber("maintenanceGrade", Integer.class);

    public final StringPath mobile = createString("mobile");

    public final StringPath modifier = createString("modifier");

    public final NumberPath<Integer> nonLifeGrade = createNumber("nonLifeGrade", Integer.class);

    public final StringPath nonLifeInsuranceCancellationDate = createString("nonLifeInsuranceCancellationDate");

    public final StringPath nonLifeInsuranceCompany = createString("nonLifeInsuranceCompany");

    public final StringPath nonLifeInsuranceQualification = createString("nonLifeInsuranceQualification");

    public final StringPath nonLifeInsuranceRegistrationDate = createString("nonLifeInsuranceRegistrationDate");

    public final NumberPath<Integer> nonLifeMaintenanceGrade = createNumber("nonLifeMaintenanceGrade", Integer.class);

    public final StringPath ovPaymentType = createString("ovPaymentType");

    public final StringPath password = createString("password");

    public final StringPath paymentMethod = createString("paymentMethod");

    public final StringPath photoFileName = createString("photoFileName");

    public final QPositionCode positionCode;

    public final StringPath recruiterCode = createString("recruiterCode");

    public final StringPath registrar = createString("registrar");

    public final StringPath remarks = createString("remarks");

    public final StringPath residentNumber = createString("residentNumber");

    public final StringPath resignDate = createString("resignDate");

    public final DateTimePath<java.time.LocalDateTime> systemDate = createDateTime("systemDate", java.time.LocalDateTime.class);

    public final StringPath workDetailAddress = createString("workDetailAddress");

    public final StringPath workFax = createString("workFax");

    public final StringPath workPhone = createString("workPhone");

    public final StringPath workplaceName = createString("workplaceName");

    public final StringPath workZipAddress = createString("workZipAddress");

    public final StringPath workZipCode = createString("workZipCode");

    public QEmployee(String variable) {
        this(Employee.class, forVariable(variable), INITS);
    }

    public QEmployee(Path<? extends Employee> path) {
        this(path.getType(), path.getMetadata(), PathInits.getFor(path.getMetadata(), INITS));
    }

    public QEmployee(PathMetadata metadata) {
        this(metadata, PathInits.getFor(metadata, INITS));
    }

    public QEmployee(PathMetadata metadata, PathInits inits) {
        this(Employee.class, metadata, inits);
    }

    public QEmployee(Class<? extends Employee> type, PathMetadata metadata, PathInits inits) {
        super(type, metadata, inits);
        this.commissionPositionCode = inits.isInitialized("commissionPositionCode") ? new QCommissionPositionCode(forProperty("commissionPositionCode")) : null;
        this.positionCode = inits.isInitialized("positionCode") ? new QPositionCode(forProperty("positionCode")) : null;
    }

}

