package com.appdoggaebi.megaliferootback.board.controller;

import com.appdoggaebi.megaliferootback.board.domain.entity.*;
import com.appdoggaebi.megaliferootback.board.domain.request.RequestBoardPost;
import com.appdoggaebi.megaliferootback.board.domain.request.RequestReplyComment;
import com.appdoggaebi.megaliferootback.board.domain.response.*;
import com.appdoggaebi.megaliferootback.board.service.BoardService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/board")
@Slf4j
public class BoardController {

    private final BoardService boardService;

    /**
     * 게시판 글 목록 조회 (페이징 + 검색)
     */
    @GetMapping("/{boardId}/posts")
    public ResponseBoardPostPage getPosts(
            @PathVariable String boardId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String searchField,
            @RequestParam(required = false) String searchKeyword) {

        return boardService.getPostsResponse(boardId, page, size, searchField, searchKeyword);
    }

    /**
     * 게시판 글 상세 조회
     */
    @GetMapping("/{boardId}/posts/{postId}")
    public ResponseEntity<Object[]> getPost(
            @PathVariable String boardId,
            @PathVariable Long postId) {

        return boardService.getPost(boardId, postId)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    /**
     * 게시판 글 등록
     */
    @PostMapping("/{boardId}/posts")
    public ResponseBoardPost createPost(
            @PathVariable String boardId,
            @RequestBody RequestBoardPost request) {

        return boardService.createPostResponse(
                boardId,
                request.getNoEmp(),
                request.getTitle(),
                request.getContents(),
                request.getCategory(),
                request.getReadlevel(),
                request.getOrgread());
    }

    /**
     * 게시판 글 수정
     */
    @PutMapping("/{boardId}/posts/{postId}")
    public ResponseBoardPost updatePost(
            @PathVariable String boardId,
            @PathVariable Long postId,
            @RequestBody Map<String, String> request) {

        return boardService.updatePostResponse(
                boardId, postId,
                request.get("title"),
                request.get("contents"),
                request.get("editNoEmp"));
    }

    /**
     * 게시판 글 삭제
     */
    @DeleteMapping("/{boardId}/posts/{postId}")
    public ResponseBoardPost deletePost(
            @PathVariable String boardId,
            @PathVariable Long postId) {

        return boardService.deletePostResponse(boardId, postId);
    }

    /**
     * 댓글 목록 조회
     */
    @GetMapping("/{boardId}/posts/{postId}/comments")
    public ResponseBoardCommentPage getComments(
            @PathVariable String boardId,
            @PathVariable Long postId) {

        return boardService.getCommentsResponse(boardId, postId);
    }

    /**
     * 대댓글 목록 조회
     */
    @GetMapping("/{boardId}/posts/{postId}/replies")
    public ResponseReplyCommentPage getReplyComments(
            @PathVariable String boardId,
            @PathVariable Long postId) {
        return boardService.getReplyCommentsResponse(boardId, postId);
    }

    /**
     * 대댓글 등록
     */
    @PostMapping("/{boardId}/posts/{postId}/replies")
    public ResponseReplyComment createReplyComment(
            @PathVariable String boardId,
            @PathVariable Long postId,
            @RequestBody RequestReplyComment request) {
        return boardService.createReplyCommentResponse(boardId, postId,
                request.getNoEmp(), request.getNmKorname(), request.getComment());
    }

    /**
     * 대댓글 삭제
     */
    @DeleteMapping("/replies/{seq}")
    public ResponseReplyComment deleteReplyComment(@PathVariable Long seq) {
        return boardService.deleteReplyCommentResponse(seq);
    }

    /**
     * 첨부파일 목록 조회
     */
    @GetMapping("/{boardId}/posts/{postId}/files")
    public ResponseEntity<List<BoREPLYCOMMENTFile>> getFiles(
            @PathVariable String boardId,
            @PathVariable Long postId) {
        return ResponseEntity.ok(boardService.getFiles(boardId, postId));
    }

    /**
     * 게시글 읽음 기록
     */
    @PostMapping("/{boardId}/posts/{postId}/read")
    public ResponseBoardPost recordRead(
            @PathVariable String boardId,
            @PathVariable Long postId,
            @RequestBody Map<String, String> request) {
        return boardService.recordReadHistoryResponse(boardId, postId, request.get("noEmp"));
    }

    /**
     * 게시글 추천
     */
    @PostMapping("/{boardId}/posts/{postId}/score")
    public ResponseBoardPost addScore(
            @PathVariable String boardId,
            @PathVariable Long postId,
            @RequestBody Map<String, Object> request) {
        return boardService.addScoreResponse("BO_BOARD_" + boardId, postId,
                (String) request.get("noEmp"), (int) request.get("point"));
    }

    /**
     * 추천 점수 조회
     */
    @GetMapping("/{boardId}/posts/{postId}/scores")
    public ResponseEntity<List<BoSCORE>> getScores(
            @PathVariable String boardId,
            @PathVariable Long postId) {
        return ResponseEntity.ok(boardService.getScores("BO_BOARD_" + boardId, postId));
    }

    /**
     * 게시글 요청사항 조회
     */
    @GetMapping("/{boardId}/posts/{postId}/requests")
    public ResponseEntity<List<BoBOARDREQUEST>> getRequests(
            @PathVariable String boardId,
            @PathVariable Long postId) {
        return ResponseEntity.ok(boardService.getRequests(boardId, postId));
    }

    /**
     * 게시판 메뉴 목록
     */
    @GetMapping("/menus")
    public ResponseBoardMenuPage getBoardMenus() {
        return boardService.getBoardMenusResponse();
    }

    /**
     * 읽음 상태 조회
     */
    @GetMapping("/{boardId}/posts/{postId}/read-status")
    public ResponseEntity<List<BoBOARDIsRead>> getReadStatus(
            @PathVariable String boardId,
            @PathVariable Long postId) {
        return ResponseEntity.ok(boardService.getReadStatus(boardId, postId));
    }

    /**
     * 비디오 목록 조회
     */
    @GetMapping("/{boardId}/posts/{postId}/videos")
    public ResponseEntity<List<BoVIDEO>> getVideos(
            @PathVariable String boardId,
            @PathVariable Long postId) {
        return ResponseEntity.ok(boardService.getVideos("BO_BOARD_" + boardId, postId));
    }
}
