package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDREQUEST;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoBoardRequestRepository extends JpaRepository<BoBOARDREQUEST, BoBOARDREQUEST.Id> {

    List<BoBOARDREQUEST> findByBoardIdAndIdx(String boardId, Long idx);

    List<BoBOARDREQUEST> findByNoEmp(String noEmp);
}
