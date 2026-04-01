package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiTRANSFERCLOSE;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FiTRANSFERCLOSERepository extends JpaRepository<FiTRANSFERCLOSE, FiTRANSFERCLOSE.Id> {

    List<FiTRANSFERCLOSE> findByAccyymm(String accyymm);

    List<FiTRANSFERCLOSE> findByAccyymmAndCdBranch(String accyymm, String cdBranch);
}
