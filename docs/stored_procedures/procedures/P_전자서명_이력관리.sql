/*
-- 전자서명 이력관리
   2021.05.17
   전자서명이력을 조회할수 있음.

  P_전자서명_이력관리 '0000000000','20210501','20210520',''

  P_전자서명_이력관리 '0000000000','20210501','99991231','','N'
*/
CREATE proc [dbo].[P_전자서명_이력관리]
    @점포코드     varchar(10)='',
    @서명일자F    varchar(8) ='',
    @서명일자T    varchar(8) ='',
    @사원코드     varchar(10)='',
    @서명완료여부 varchar(1) = ''
AS
BEGIN
    SET NOCOUNT ON;

    SET @서명완료여부 = ISNULL(@서명완료여부,'')
    SET @사원코드 = ISNULL(@사원코드,'')
    SET @서명완료여부 = (CASE WHEN ISNULL(@서명완료여부,'') = 'Y' THEN 'Y' ELSE 'N' END)
    
    -- 최종이력
    IF @서명완료여부 = 'Y'
    BEGIN
        SELECT  A.TX_SEQ_NO, A.사원코드, A.사업단코드
                ,CONVERT(VARCHAR(8), B.등록일자,112) AS 처리일자
                ,C.사업단명, C.본부명, C.지점명, C.센터명, C.팀명 ,C.사원명 , C.직급명_NEW AS 직급
                ,B.문서구분 AS 대상자구분
                ,A.본인인증구분,B.카드번호, B.카드사구분
                ,CONVERT(VARCHAR(30),A.등록일자,120) AS 전자서명_등록일시
                ,A.전자서명_완료여부
                ,(CASE WHEN ISNULL(B.진행상태,'') IN('본인인증','최종동의','전자서명완료','계약서발행') THEN B.진행상태 ELSE '동의작성중' END) AS 진행상태
                ,A.지점장사번 AS 지점장사원코드
                ,E.사원명 AS 지점장명
                ,CONVERT(VARCHAR(30),A.등록일자,120) AS 등록일자
                ,B.계약서_발행여부
                ,CONVERT(VARCHAR(30),B.계약서_발행일시,120) AS 계약서_발행일시
        FROM    전자서명 AS A (NOLOCK)
        INNER JOIN
                전자서명_동의내역 AS B (NOLOCK)
        ON      A.사업단코드 = B.사업단코드
        AND     A.사원코드 = B.사원코드
        AND     A.TX_SEQ_NO = B.TX_SEQ_NO
        INNER JOIN
                사원마스터V AS C (NOLOCK)
        ON      A.사원코드 = C.사원코드 
        INNER JOIN
                F_ORG_TOPDOWN(@점포코드) AS D
        ON      C.직상점포코드 = D.점포코드 
        LEFT OUTER JOIN
                사원마스터 AS E (NOLOCK)
        ON      A.지점장사번 = E.사원코드
        WHERE   CONVERT(VARCHAR(8), B.등록일자,112) BETWEEN @서명일자F AND @서명일자T
        AND     A.사원코드 LIKE @사원코드 +'%'
        ORDER BY 처리일자 DESC, D.순서3

        RETURN
    END -- END OF IF

    -- 진행중 데이터 포함내용
    SELECT  A.TX_SEQ_NO, A.사원코드, A.사업단코드
            ,CONVERT(VARCHAR(8), A.등록일자,112) AS 처리일자
            ,B.사업단명, B.본부명, B.지점명, B.센터명, B.팀명 ,B.사원명
            ,B.직급명_NEW AS 직급
            ,A.문서구분 AS 대상자구분
            ,A.본인인증구분,A.카드번호,A.카드사구분
            ,CONVERT(VARCHAR(30),A.등록일자,120) AS 전자서명_등록일시
            ,A.전자서명_완료여부
            ,(CASE WHEN ISNULL(A.진행상태,'') IN('본인인증','최종동의','전자서명완료','계약서발행') THEN A.진행상태 ELSE '동의작성중' END) AS 진행상태
            ,A.지점장사원코드
            ,D.사원명 AS 지점장명
            ,CONVERT(VARCHAR(30),A.등록일자,120) AS 등록일자
            ,A.계약서_발행여부
            ,CONVERT(VARCHAR(30),A.계약서_발행일시,120) AS 계약서_발행일시
    FROM    전자서명_동의내역 AS A (NOLOCK)
    INNER JOIN
            사원마스터V AS B (NOLOCK)
    ON      A.사원코드 = B.사원코드 
    INNER JOIN
            F_ORG_TOPDOWN(@점포코드) AS C
    ON      B.직상점포코드 = C.점포코드 
    LEFT OUTER JOIN
            사원마스터 AS D (NOLOCK)
    ON      A.지점장사원코드 = D.사원코드
    WHERE   CONVERT(VARCHAR(8),A.등록일자,112) BETWEEN @서명일자F AND @서명일자T
    AND     A.사원코드 LIKE @사원코드 +'%'
    ORDER BY 전자서명_등록일시 DESC, c.순서3

END
