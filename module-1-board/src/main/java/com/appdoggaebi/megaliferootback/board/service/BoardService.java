package com.appdoggaebi.megaliferootback.board.service;

import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardComment;
import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardMenu;
import com.appdoggaebi.megaliferootback.board.domain.dto.DtoBoardPost;
import com.appdoggaebi.megaliferootback.board.domain.dto.DtoReplyComment;
import com.appdoggaebi.megaliferootback.board.domain.entity.*;
import com.appdoggaebi.megaliferootback.board.domain.response.*;
import com.appdoggaebi.megaliferootback.board.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.Query;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class BoardService {

    private final BoBoardRepository boBoardRepository;
    private final BoBoardCommentRepository boBoardCommentRepository;
    private final BoReplyCommentRepository boReplyCommentRepository;
    private final BoReplyCommentFileRepository boReplyCommentFileRepository;
    private final BoBoardHisRepository boBoardHisRepository;
    private final BoScoreRepository boScoreRepository;
    private final BoVideoRepository boVideoRepository;
    private final BoBoardRequestRepository boBoardRequestRepository;
    private final BoBoardPayExRepository boBoardPayExRepository;
    private final BoBoardMenuRepository boBoardMenuRepository;
    private final BoBoardIsReadRepository boBoardIsReadRepository;

    @PersistenceContext
    private EntityManager entityManager;

    /**
     * 게시판 글 목록 조회 (동적 테이블명 - native query)
     * boardId에 따라 BO_BOARD_00001 ~ BO_BOARD_00056 테이블을 조회
     */
    @SuppressWarnings("unchecked")
    public Page<Object[]> getPosts(String boardId, int page, int size, String searchField, String searchKeyword) {
        String tableName = "BO_BOARD_" + boardId;
        Pageable pageable = PageRequest.of(page, size);

        String countSql = "SELECT COUNT(*) FROM [" + tableName + "] b " +
                "LEFT JOIN [사원마스터$$] e1 ON b.NO_EMP = e1.사원코드 " +
                "WHERE b.DELYN = 0";
        String dataSql = "SELECT b.IDX, b.CATEGORY, b.TITLE, b.READCOUNT, b.NO_EMP, b.REGDATE, b.EDITDATE, b.EDIT_NO_EMP, b.FILECOUNT, b.REPLYCOUNT, " +
                "e1.사원명 AS REG_NAME, e2.사원명 AS EDIT_NAME " +
                "FROM [" + tableName + "] b " +
                "LEFT JOIN [사원마스터$$] e1 ON b.NO_EMP = e1.사원코드 " +
                "LEFT JOIN [사원마스터$$] e2 ON b.EDIT_NO_EMP = e2.사원코드 " +
                "WHERE b.DELYN = 0";

        if (searchKeyword != null && !searchKeyword.isEmpty()) {
            String column = "b.TITLE";
            if ("content".equals(searchField)) {
                column = "b.CONTENTS";
            } else if ("registrant".equals(searchField)) {
                column = "e1.사원명";
            }
            String searchCondition = " AND (" + column + " LIKE :keyword)";
            countSql += searchCondition;
            dataSql += searchCondition;
        }

        dataSql += " ORDER BY b.IDX DESC OFFSET :offset ROWS FETCH NEXT :size ROWS ONLY";

        Query countQuery = entityManager.createNativeQuery(countSql);
        Query dataQuery = entityManager.createNativeQuery(dataSql);

        if (searchKeyword != null && !searchKeyword.isEmpty()) {
            String keyword = "%" + searchKeyword + "%";
            countQuery.setParameter("keyword", keyword);
            dataQuery.setParameter("keyword", keyword);
        }

        dataQuery.setParameter("offset", page * size);
        dataQuery.setParameter("size", size);

        Long totalCount = ((Number) countQuery.getSingleResult()).longValue();
        List<Object[]> resultList = dataQuery.getResultList();

        return new PageImpl<>(resultList, pageable, totalCount);
    }

    /**
     * 게시판 글 상세 조회 (동적 테이블명 - native query, 사원/점포 JOIN)
     */
    @SuppressWarnings("unchecked")
    public Optional<Object[]> getPost(String boardId, Long postId) {
        String tableName = "BO_BOARD_" + boardId;
        String sql = "SELECT b.IDX, b.CATEGORY, b.TITLE, b.CONTENTS, b.READCOUNT, " +
                "b.NO_EMP, b.REGDATE, b.EDITDATE, b.EDIT_NO_EMP, b.FILECOUNT, b.REPLYCOUNT, b.MOVIEURL, " +
                "e1.사원명 AS REG_NAME, s1.점포명 AS REG_STORE_NAME, " +
                "e2.사원명 AS EDIT_NAME " +
                "FROM [" + tableName + "] b " +
                "LEFT JOIN [사원마스터$$] e1 ON b.NO_EMP = e1.사원코드 " +
                "LEFT JOIN [점포마스터] s1 ON e1.점포코드 = s1.점포코드 " +
                "LEFT JOIN [사원마스터$$] e2 ON b.EDIT_NO_EMP = e2.사원코드 " +
                "WHERE b.IDX = :postId AND b.DELYN = 0";

        Query query = entityManager.createNativeQuery(sql);
        query.setParameter("postId", postId);

        List<Object[]> result = query.getResultList();
        return result.isEmpty() ? Optional.empty() : Optional.of(result.get(0));
    }

    /**
     * 게시판 글 등록 (동적 테이블명 - native query)
     */
    @Transactional
    public void createPost(String boardId, String noEmp, String title, String contents,
                           String category, String readlevel, String orgread) {
        String tableName = "BO_BOARD_" + boardId;
        String sql = "INSERT INTO [" + tableName + "] " +
                "(NO_EMP, TITLE, CONTENTS, CATEGORY, READLEVEL, ORGREAD, " +
                "READCOUNT, REPLYCOUNT, FILECOUNT, VOTE, DELYN, MOVEGBN, REGDATE) " +
                "VALUES (:noEmp, :title, :contents, :category, :readlevel, :orgread, " +
                "0, 0, 0, 0, 0, 0, GETDATE())";

        Query query = entityManager.createNativeQuery(sql);
        query.setParameter("noEmp", noEmp);
        query.setParameter("title", title);
        query.setParameter("contents", contents);
        query.setParameter("category", category != null ? category : "");
        query.setParameter("readlevel", readlevel != null ? readlevel : "");
        query.setParameter("orgread", orgread != null ? orgread : "");
        query.executeUpdate();
    }

    /**
     * 게시판 글 수정 (동적 테이블명 - native query)
     */
    @Transactional
    public void updatePost(String boardId, Long postId, String title, String contents,
                           String editNoEmp) {
        String tableName = "BO_BOARD_" + boardId;
        String sql = "UPDATE [" + tableName + "] " +
                "SET TITLE = :title, CONTENTS = :contents, EDIT_NO_EMP = :editNoEmp, " +
                "EDITDATE = GETDATE() WHERE IDX = :postId";

        Query query = entityManager.createNativeQuery(sql);
        query.setParameter("title", title);
        query.setParameter("contents", contents);
        query.setParameter("editNoEmp", editNoEmp);
        query.setParameter("postId", postId);
        query.executeUpdate();
    }

    /**
     * 게시판 글 삭제 (소프트 삭제 - 동적 테이블명)
     */
    @Transactional
    public void deletePost(String boardId, Long postId) {
        String tableName = "BO_BOARD_" + boardId;
        String sql = "UPDATE [" + tableName + "] SET DELYN = 1 WHERE IDX = :postId";

        Query query = entityManager.createNativeQuery(sql);
        query.setParameter("postId", postId);
        query.executeUpdate();
    }

    /**
     * 댓글 목록 조회
     */
    public List<BoBOARDCOMMENT> getComments(String boardId, Long postId) {
        return boBoardCommentRepository.findByBoardIdAndIdxOrderBySeqAsc(boardId, postId);
    }

    /**
     * 대댓글 목록 조회
     */
    public List<BoREPLYCOMMENT> getReplyComments(String boardId, Long postId) {
        return boReplyCommentRepository.findByBoardIdAndIdxOrderBySeqAsc(boardId, postId);
    }

    /**
     * 대댓글 등록
     */
    @Transactional
    public void createReplyComment(String boardId, Long postId, String noEmp, String nmKorname, String comment) {
        String sql = "INSERT INTO BO_REPLY_COMMENT (BOARD_ID, IDX, NO_EMP, NM_KORNAME, COMMENT, Regdate, Editdate, DEL_YN) " +
                "VALUES (:boardId, :idx, :noEmp, :nmKorname, :comment, GETDATE(), GETDATE(), 0)";
        Query query = entityManager.createNativeQuery(sql);
        query.setParameter("boardId", boardId);
        query.setParameter("idx", postId);
        query.setParameter("noEmp", noEmp);
        query.setParameter("nmKorname", nmKorname);
        query.setParameter("comment", comment);
        query.executeUpdate();
    }

    /**
     * 대댓글 삭제 (soft delete)
     */
    @Transactional
    public void deleteReplyComment(Long seq) {
        String sql = "UPDATE BO_REPLY_COMMENT SET DEL_YN = 1 WHERE SEQ = :seq";
        Query query = entityManager.createNativeQuery(sql);
        query.setParameter("seq", seq);
        query.executeUpdate();
    }

    /**
     * 첨부파일 목록 조회
     */
    public List<BoREPLYCOMMENTFile> getFiles(String boardId, Long postId) {
        return boReplyCommentFileRepository.findByBoardIdAndIdx(boardId, postId);
    }

    /**
     * 게시판 읽음 기록 저장
     */
    @Transactional
    public void recordReadHistory(String boardId, Long postId, String noEmp) {
        String sql = "INSERT INTO BO_BOARD_HIS (BOARD_ID, IDX, NO_EMP, READDATE) VALUES (:boardId, :idx, :noEmp, GETDATE())";
        Query query = entityManager.createNativeQuery(sql);
        query.setParameter("boardId", boardId);
        query.setParameter("idx", postId);
        query.setParameter("noEmp", noEmp);
        query.executeUpdate();

        // 조회수 증가
        String updateSql = "UPDATE [BO_BOARD_" + boardId + "] SET READCOUNT = ISNULL(READCOUNT, 0) + 1 WHERE IDX = :idx";
        Query updateQuery = entityManager.createNativeQuery(updateSql);
        updateQuery.setParameter("idx", postId);
        updateQuery.executeUpdate();
    }

    /**
     * 게시글 추천/점수 등록
     */
    @Transactional
    public void addScore(String tableName, Long postId, String noEmp, int point) {
        String sql = "INSERT INTO BO_SCORE (TABLENAME, IDX, POINT, NO_EMP) VALUES (:tableName, :idx, :point, :noEmp)";
        Query query = entityManager.createNativeQuery(sql);
        query.setParameter("tableName", tableName);
        query.setParameter("idx", postId);
        query.setParameter("point", point);
        query.setParameter("noEmp", noEmp);
        query.executeUpdate();
    }

    /**
     * 추천 점수 조회
     */
    public List<BoSCORE> getScores(String tableName, Long postId) {
        return boScoreRepository.findByTablenameAndIdx(tableName, postId);
    }

    /**
     * 게시글 요청사항 목록
     */
    public List<BoBOARDREQUEST> getRequests(String boardId, Long postId) {
        return boBoardRequestRepository.findByBoardIdAndIdx(boardId, postId);
    }

    /**
     * 게시판 메뉴 목록 조회
     */
    public List<BoBOARDMenu> getBoardMenus() {
        return boBoardMenuRepository.findByDelynOrderByIdxDesc(0);
    }

    /**
     * 게시글 읽음 상태 조회
     */
    public List<BoBOARDIsRead> getReadStatus(String boardId, Long postId) {
        return boBoardIsReadRepository.findByBoardIdAndBoardIdx(boardId, postId);
    }

    /**
     * 비디오 목록 조회
     */
    public List<BoVIDEO> getVideos(String boardName, Long postId) {
        return boVideoRepository.findByBoardnameAndIdx(boardName, postId);
    }

    // ========== Response Methods ==========

    /**
     * 게시판 글 목록 조회 - Response
     */
    public ResponseBoardPostPage getPostsResponse(String boardId, int page, int size, String searchField, String searchKeyword) {
        ResponseBoardPostPage response = new ResponseBoardPostPage();
        try {
            Page<Object[]> posts = getPosts(boardId, page, size, searchField, searchKeyword);
            List<DtoBoardPost> dtoList = posts.getContent().stream()
                    .map(DtoBoardPost::fromNativeQuery)
                    .collect(Collectors.toList());
            response.setResult(true);
            response.setMessage("게시글 목록 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(posts.getTotalElements());
            response.setTotalPages(posts.getTotalPages());
            response.setSize(posts.getSize());
            response.setCurrentPage(posts.getNumber());
        } catch (Exception e) {
            log.error("게시글 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("게시글 목록 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 댓글 목록 조회 - Response
     */
    public ResponseBoardCommentPage getCommentsResponse(String boardId, Long postId) {
        ResponseBoardCommentPage response = new ResponseBoardCommentPage();
        try {
            List<BoBOARDCOMMENT> comments = getComments(boardId, postId);
            List<DtoBoardComment> dtoList = comments.stream()
                    .map(DtoBoardComment::new)
                    .collect(Collectors.toList());
            response.setResult(true);
            response.setMessage("댓글 목록 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("댓글 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("댓글 목록 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 대댓글 목록 조회 - Response
     */
    public ResponseReplyCommentPage getReplyCommentsResponse(String boardId, Long postId) {
        ResponseReplyCommentPage response = new ResponseReplyCommentPage();
        try {
            List<BoREPLYCOMMENT> replies = getReplyComments(boardId, postId);
            List<DtoReplyComment> dtoList = replies.stream()
                    .map(DtoReplyComment::new)
                    .collect(Collectors.toList());
            response.setResult(true);
            response.setMessage("대댓글 목록 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("대댓글 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("대댓글 목록 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 대댓글 등록 - Response
     */
    @Transactional
    public ResponseReplyComment createReplyCommentResponse(String boardId, Long postId,
                                                           String noEmp, String nmKorname, String comment) {
        ResponseReplyComment response = new ResponseReplyComment();
        try {
            createReplyComment(boardId, postId, noEmp, nmKorname, comment);
            response.setResult(true);
            response.setMessage("대댓글 등록 성공");
        } catch (Exception e) {
            log.error("대댓글 등록 실패", e);
            response.setResult(false);
            response.setMessage("대댓글 등록 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 대댓글 삭제 - Response
     */
    @Transactional
    public ResponseReplyComment deleteReplyCommentResponse(Long seq) {
        ResponseReplyComment response = new ResponseReplyComment();
        try {
            deleteReplyComment(seq);
            response.setResult(true);
            response.setMessage("대댓글 삭제 성공");
        } catch (Exception e) {
            log.error("대댓글 삭제 실패", e);
            response.setResult(false);
            response.setMessage("대댓글 삭제 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 게시판 글 등록 - Response
     */
    @Transactional
    public ResponseBoardPost createPostResponse(String boardId, String noEmp, String title, String contents,
                                                String category, String readlevel, String orgread) {
        ResponseBoardPost response = new ResponseBoardPost();
        try {
            createPost(boardId, noEmp, title, contents, category, readlevel, orgread);
            response.setResult(true);
            response.setMessage("게시글 등록 성공");
        } catch (Exception e) {
            log.error("게시글 등록 실패", e);
            response.setResult(false);
            response.setMessage("게시글 등록 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 게시판 글 수정 - Response
     */
    @Transactional
    public ResponseBoardPost updatePostResponse(String boardId, Long postId, String title,
                                                String contents, String editNoEmp) {
        ResponseBoardPost response = new ResponseBoardPost();
        try {
            updatePost(boardId, postId, title, contents, editNoEmp);
            response.setResult(true);
            response.setMessage("게시글 수정 성공");
        } catch (Exception e) {
            log.error("게시글 수정 실패", e);
            response.setResult(false);
            response.setMessage("게시글 수정 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 게시판 글 삭제 - Response
     */
    @Transactional
    public ResponseBoardPost deletePostResponse(String boardId, Long postId) {
        ResponseBoardPost response = new ResponseBoardPost();
        try {
            deletePost(boardId, postId);
            response.setResult(true);
            response.setMessage("게시글 삭제 성공");
        } catch (Exception e) {
            log.error("게시글 삭제 실패", e);
            response.setResult(false);
            response.setMessage("게시글 삭제 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 게시판 메뉴 목록 조회 - Response
     */
    public ResponseBoardMenuPage getBoardMenusResponse() {
        ResponseBoardMenuPage response = new ResponseBoardMenuPage();
        try {
            List<BoBOARDMenu> menus = getBoardMenus();
            List<DtoBoardMenu> dtoList = menus.stream()
                    .map(DtoBoardMenu::new)
                    .collect(Collectors.toList());
            response.setResult(true);
            response.setMessage("게시판 메뉴 목록 조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("게시판 메뉴 목록 조회 실패", e);
            response.setResult(false);
            response.setMessage("게시판 메뉴 목록 조회 실패: " + e.getMessage());
            response.setContent(List.of());
        }
        return response;
    }

    /**
     * 게시글 읽음 기록 - Response
     */
    @Transactional
    public ResponseBoardPost recordReadHistoryResponse(String boardId, Long postId, String noEmp) {
        ResponseBoardPost response = new ResponseBoardPost();
        try {
            recordReadHistory(boardId, postId, noEmp);
            response.setResult(true);
            response.setMessage("읽음 기록 저장 성공");
        } catch (Exception e) {
            log.error("읽음 기록 저장 실패", e);
            response.setResult(false);
            response.setMessage("읽음 기록 저장 실패: " + e.getMessage());
        }
        return response;
    }

    /**
     * 게시글 추천 - Response
     */
    @Transactional
    public ResponseBoardPost addScoreResponse(String tableName, Long postId, String noEmp, int point) {
        ResponseBoardPost response = new ResponseBoardPost();
        try {
            addScore(tableName, postId, noEmp, point);
            response.setResult(true);
            response.setMessage("추천 등록 성공");
        } catch (Exception e) {
            log.error("추천 등록 실패", e);
            response.setResult(false);
            response.setMessage("추천 등록 실패: " + e.getMessage());
        }
        return response;
    }
}
