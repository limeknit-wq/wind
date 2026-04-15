package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.PayBusinessSDDeclaration;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PayBusinessSDDeclarationRepository
        extends JpaRepository<PayBusinessSDDeclaration, Long>,
                JpaSpecificationExecutor<PayBusinessSDDeclaration> {

    List<PayBusinessSDDeclaration> findByPayment(String payment);
}
