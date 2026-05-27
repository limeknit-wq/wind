CREATE VIEW dbo.사원_인사유의자관리V
AS
SELECT  a.일련번호, a.사원코드, (CASE WHEN isnull(a.주민번호, '') = '' THEN a.주민번호 ELSE b.주민번호 END) AS 주민번호, a.보험사코드, dbo.UFN_GET_NMCODE('IS01', a.보험사코드) 
               AS 보험사명, a.유의내용, a.사전통보, dbo.UFN_GET_NMCODE('HU208', a.사전통보) AS 사전통보명, a.심의_1차, a.최종결과, dbo.UFN_GET_NMCODE('HU207', a.최종결과) 
               AS 최종결과명, a.비고, b.사원명, b.위촉일자, b.해촉일자, b.직책, b.직상점포코드, b.본부, b.본부명, b.지사, b.지사명, b.지점, b.지점명, b.팀, b.팀명, a.등록사원코드, a.등록일자, 
               a.수정사원코드, a.수정일자, a.인사유의등록일자
FROM     dbo.사원_인사유의자관리 AS a WITH (nolock) INNER JOIN
               dbo.사원마스터V AS b WITH (nolock) ON a.사원코드 = b.사원코드
