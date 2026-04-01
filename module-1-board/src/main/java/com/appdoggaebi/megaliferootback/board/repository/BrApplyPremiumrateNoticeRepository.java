package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BrApplyPremiumrateNotice;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BrApplyPremiumrateNoticeRepository extends JpaRepository<BrApplyPremiumrateNotice, BrApplyPremiumrateNotice.Id> {

    List<BrApplyPremiumrateNotice> findByIsrcorpcd(String isrcorpcd);

    List<BrApplyPremiumrateNotice> findByAccyymm(String accyymm);
}
