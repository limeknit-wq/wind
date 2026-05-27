

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-28>
-- Description:	<Description,,> delete FROM 점포_임대료_마스터 where 건물명 = 'test' 
-- SELECT 점포코드,* from 점포_임대료_마스터 where 직상점포코드 = '0000000002'
-- exec P_StoreLeaseManagement_점포_임대료_마스터_조회 '0000000000','20200201', '20200210'
-- select * from 점포_임대료_마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_마스터_조회]

@점포코드		varchar(10)=''
, @시작일자		varchar(8)=''
, @종료일자		varchar(8)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT A.일련번호 
			,c.사업단명
			,c.본부명 as 본부명 
			,c.지점명
			,c.점포코드
			,c.협회등록지점장명 AS 지점장명
			,ISNULL(COUNT(C.점포코드),0) AS 소속설계사수
			, A.보증금
			, A.임차료
			, A.정액관리비
			, A.계약시작일 
			, A.계약종료일
			, A.채권보전
			, A.계약면적
			, A.전용면적
			, A.임대인
			, A.첨부파일명
			, A.첨부파일경로
			
			, A.대출유무	
			, A.대출일		
			, A.대출금		
			, A.대출갱신일
			, A.대출상환일

			, A.건물명
			, A.주소
			, A.비고  
			
--			, CAST(ISNULL(a.전용면적,0)/ISNULL(a.계약면적,1)*100 AS DECIMAL(4,2)) AS 전용율
--			, CONVERT( INT,
--				((a.보증금 * 28 / 1000 / 12) + (ISNULL(a.임차료,0) + ISNULL(a.정액관리비,0))) / 전용면적
--				--((a.보증금*2.8/100)/12 + ISNULL(a.월세,0) + ISNULL(a.정액관리비,0))/ISNULL(a.전용면적,1)/1000
--			) AS NOC

			,a.등록사원코드
			,TD.순서3

	FROM 점포_임대료_마스터 a
	INNER JOIN 점포마스터V C ON A.점포코드 = C.점포코드
	--LEFT OUTER JOIN 점포마스터V D ON A.점포코드 = D.점포코드 --AND CONVERT(VARCHAR(6) ,GETDATE(),112) BETWEEN D.시작년월 AND D.종료년월
	--LEFT OUTER JOIN 사원마스터V E ON D.협회등록지점장코드 = E.사원코드
	inner join F_ORG_TopDown(@점포코드) TD on TD.점포코드 = A.점포코드

	WHERE A.계약시작일 BETWEEN @시작일자 AND @종료일자 
	--AND	C.본부 <> '0000000180'
	
	--AND CONVERT(VARCHAR(6) ,GETDATE(),112) BETWEEN C.시작년월 AND C.종료년월

	GROUP BY
	A.일련번호
	,c.본부명, c.지점명,c.점포명
	,c.지점
	,c.점포코드
	,건물명  
	,계약시작일 
	,계약종료일
	,a.주소
	,a.보증금
	,a.임차료
	,a.등록사원코드
	,a.점포코드
	,c.협회등록지점장명
	,c.팀명,c.팀
	,a.정액관리비
	,a.채권보전
	,a.계약면적
	,a.전용면적
	,a.임대인
	,a.첨부파일명
	,a.첨부파일경로
	,a.비고
	,c.사업단명,c.지점명
	, A.대출유무	
	, A.대출일		
	, A.대출금		
	, A.대출갱신일
	, A.대출상환일
	,TD.순서3
	order by 계약종료일, TD.순서3

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
