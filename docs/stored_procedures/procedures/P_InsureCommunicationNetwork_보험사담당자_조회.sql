-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.10
-- Description:	원수사 점포코드/원수사 담당자

-- EXEC P_InsureCommunicationNetwork_보험사담당자_조회 '0000000001',''

-- select * from 점포_보험사담당자
-- =============================================
CREATE PROCEDURE [dbo].[P_InsureCommunicationNetwork_보험사담당자_조회]
@점포코드		AS NVARCHAR(10)
,@보험사코드	AS NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;
	 
	
	IF isnull(@점포코드,'') = '' BEGIN SET @점포코드 = '0000000001' END

	--신청
	SELECT	BD.점포코드
	,		BD.점포명
	,		DT.등록지사코드 보험사등록대리점코드
	,		BD.ISRCORPCD	AS 보험사코드
	
	
	,		CT.보험사관리부점명
	,		CT.보험사등록대리점명
	,		CT.보험사지점장명
	,		CT.보험사지점장연락처
	,		CT.보험사업무지원담당1
	,		CT.보험사업무지원담당2
	,		CT.보험사업무지원담당3
	,		CT.보험사연락처
	,		CT.보험사팩스번호
	,		CT.보험사우편번호
	,		CT.보험사주소
	,		CT.비고
	,		CT.개설일자
	,		CT.폐쇄일자

	,		BD.본부명
	,		BD.지사명
   
	,		CONVERT(NVARCHAR(22), DATEADD(d, 0, CT.수정일자), 120)		AS 수정일자
	FROM	(
			SELECT	OG.*
			,		S1.*
			FROM	(
					SELECT	AC.본부명
					,		AC.지사명
					,		AC.지점   as 점포코드			 
					,		AC.지점명 as 점포명			 
					,	    AC.순서3  
					FROM	F_ORG_TopDown_현시점(@점포코드) AC  
					WHERE	AC.사용여부 = 'T'
					AND		AC.점포영업유무 = 'T'
					--AND		AC.점포코드 NOT IN ('0000000001','0000000271','0000000920','0000000916','0000000915','0000000896','0000000897')
												--KGA에셋, 자동차업무팀, 본사직할 지점, 자동차직할지점1, 자동차직할지점2, 원수사, 대외협력팀
					AND		AC.조직구분코드 ='05' -- isnull(AC.지점,'') <> ''
					)	OG
					,
					(
					SELECT	CD_CODE		AS ISRCORPCD
					,		NM_CODE		AS ISRCORPNM
					,		NO_SORT		AS NO_SORT2
					FROM	SY_HRCODE
					WHERE	CL_CODE	= 'IS01'
					AND		CD_CODE	NOT IN ('*','ISR211','CAR')
					AND		YN_USE	= 'T'
					AND		CD_CODE LIKE @보험사코드 +'%'
					)	S1
			)	BD

			LEFT OUTER JOIN 점포_보험사담당자	CT	ON	BD.점포코드 = CT.점포코드 AND BD.ISRCORPCD = CT.보험사코드
			left outer join 점포_원수사등록지사코드 DT on BD.점포코드 = DT.점포코드 and BD.ISRCORPCD = DT.보험사코드		
	ORDER BY BD.순서3



	/*
	SELECT	IE.점포코드 -- 지점명
	,		CD.점포명
	,		IE.보험사코드
	,		IE.보험사등록대리점코드
	
	,		IE.보험사관리부점명
	,		IE.보험사등록대리점명
	,		IE.보험사지점장명
	,		IE.보험사지점장연락처

	,		IE.보험사업무지원담당1
	,		IE.보험사업무지원담당2
	,		IE.보험사업무지원담당3

	,		IE.보험사연락처
	,		IE.보험사팩스번호
	,		IE.보험사우편번호
	,		IE.보험사주소

	,		IE.비고

	,		IE.개설일자
	,		IE.폐쇄일자

	,		CD.단축본부명			AS 본부명
	,		CD.지사명
 
	,		CONVERT(NVARCHAR(22), DATEADD(d, 0, IE.수정일자), 120)	AS 수정일자
	
	,		CASE WHEN IE.점포코드 = '0000000010' THEN 0 ELSE CD.순서3 END AS 순서99

	FROM	점포_보험사담당자						IE
			INNER JOIN	F_ORG_TopDown_현시점(@점포코드)	CD	ON	IE.점포코드 = CD.점포코드
					

	WHERE	보험사코드 LIKE @보험사코드 +'%'

	ORDER BY 순서99,점포명
	 */
END
