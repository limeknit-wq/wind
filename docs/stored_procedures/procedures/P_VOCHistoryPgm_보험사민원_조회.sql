-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.02
-- Description:	보험사민원_조회
-- EXEC P_VOCHistoryPgm_보험사민원_조회 '','','20151101','20160602'
-- SELECT * FROM 리스크_VOC민원 where 접수일자 in ('20160601','20160602')
-- select * from 점포마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_VOCHistoryPgm_보험사민원_조회]
@보험사코드			AS VARCHAR(10)	= ''
,@수금_사원번호		AS VARCHAR(10)	= ''
,@시작일자			AS VARCHAR(8)	= ''
,@종료일자			AS VARCHAR(8)	= ''
,@점포코드			AS VARCHAR(10)	= ''
,@불완전판매사유	AS VARCHAR(10)	= ''

AS
BEGIN

	SET NOCOUNT ON;

	SELECT	  VC.지급일자
			, VC.수금_사원번호
			, VC.보험사코드
			, VC.민원인성명
			, VC.증권번호
			, '' 불완전판매사유
   
			, VC.일련번호
			, VC.접수일자
			
			, VC.수금_본부코드
			/*, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.수금_본부코드)	AS 수금_본부명
			, '' 수금_지사코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.수금_지사코드)	AS 수금_지사명
			, VC.수금_지점코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.수금_지점코드)	AS 수금_지점명
			*/
			, VC.수금_사원명
			
			, VC.보험시작일_계약일
			, VC.상품명 
			, VC.월보험료_합계보험료
			, VC.납입월분_최종월도
			, VC.최종납입회차
			/*, REPLACE(RTRIM(LTRIM(VC.기존계약상태)),' ','')	 AS 기존계약상태		 
			, REPLACE(RTRIM(LTRIM(VC.지점입력계약상태)),' ','')	 AS 지점입력계약상태
			
			, '' 계약관리자_본부코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.계약관리자_본부코드)	AS 계약관리자_본부명
			, VC.계약관리자_지사코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.계약관리자_지사코드)	AS 계약관리자_지사명
			, VC.계약관리자_지점코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.계약관리자_지점코드)	AS 계약관리자_지점명
			, VC.계약관리자_사원번호
			, VC.계약관리자_사원명
			*/
			, VC.모집인_본부코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.모집인_본부코드)	AS 모집인_본부명
			, VC.모집인_지사코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.모집인_지사코드)	AS 모집인_지사명
			, VC.모집인_지점코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.모집인_지점코드)	AS 모집인_지점명
			, VC.모집인_사원번호
			, VC.모집인_사원명
			
			, VC.수용여부
			, VC.기타

			, VC.수금인_본부코드
			, VC.수금인_지사코드
			, VC.수금인_지점코드
			, VC.수금인_사원번호
			, VC.수금인_사원명
			, VC.업로드사용인코드
			--, VC.삭제여부
			/*
			, CASE WHEN VC.수금_지점코드 <> '' THEN VC.수금_지점코드
				 WHEN VC.수금_지사코드 <> '' AND VC.수금_지점코드 = '' THEN VC.수금_지사코드
				 WHEN VC.수금_본부코드 <> '' AND VC.수금_지사코드 = '' AND VC.수금_지점코드 = '' THEN VC.수금_본부코드
			  END AS 직상점포코드
			  */
	INTO	#결과
	FROM	리스크_VOC민원 AS VC (NOLOCK)
	WHERE	VC.접수일자		 BETWEEN @시작일자 AND @종료일자
	AND		VC.수금_사원번호 LIKE @수금_사원번호 +'%'
	AND		VC.보험사코드	 LIKE @보험사코드 +'%'
	AND		VC.삭제여부	= 'F'
	--AND		VC.불완전판매사유 LIKE @불완전판매사유 +'%'
	


	SELECT	VC.*
	FROM	#결과 VC
	/*INNER JOIN
			F_ORG_TopDown(@점포코드) TD
	ON		VC.직상점포코드 = TD.점포코드
	ORDER BY VC.접수일자, VC.수금_사원번호
	*/
END

