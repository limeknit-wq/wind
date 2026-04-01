package com.appdoggaebi.megaliferootback.board.repository;

import com.appdoggaebi.megaliferootback.board.domain.entity.BoBOARDCOMMENT;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface BoBoardCommentRepository extends JpaRepository<BoBOARDCOMMENT, Long> {

    List<BoBOARDCOMMENT> findByBoardIdAndIdxOrderBySeqAsc(String boardId, Long idx);

    List<BoBOARDCOMMENT> findByBoardId(String boardId);

    List<BoBOARDCOMMENT> findByIdx(Long idx);
}
