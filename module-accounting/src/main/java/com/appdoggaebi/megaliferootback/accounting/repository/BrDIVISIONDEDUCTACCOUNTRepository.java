package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVISIONDEDUCTACCOUNT;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BrDIVISIONDEDUCTACCOUNTRepository
        extends JpaRepository<BrDIVISIONDEDUCTACCOUNT, BrDIVISIONDEDUCTACCOUNT.Id> {

    List<BrDIVISIONDEDUCTACCOUNT> findByAccyymm(String accyymm);

    List<BrDIVISIONDEDUCTACCOUNT> findByAccyymmAndCdDivision(String accyymm, String cdDivision);
}
