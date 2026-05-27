

-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-03-13
-- Description: JointWork 조회

-- exec P_JointWorkMag_조회 '0000000001','신청','','20190401','20190431','','','00002'
-- ==================================================
CREATE PROCEDURE [dbo].[P_JointWorkMag_조회]
@점포코드			AS VARCHAR(10)
,@조회일자구분		AS VARCHAR(4)
,@조회구분			AS VARCHAR(3)
,@신청시작일자		AS VARCHAR(8)
,@신청종료일자		AS VARCHAR(8)
,@사원코드			AS VARCHAR(10)
,@사원명			AS VARCHAR(40)
,@권한코드			AS VARCHAR(5)
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT  
				a.일련번호
				,hu.지점명
				,hu.권한명
				,hu.권한코드
				,hu.사원명 as 멘티사원명
				,멘티사원코드
				,a.신청일자
				,a.jw일자 
				,b1.nm_code as jw구분 
				,멘토사번
				,hu2.사원명 as 멘토명
				,a.MP사번
				,hu3.사원명 as MP명
				,b2.nm_code 멘토상태
				,case when isnull(MP코멘트,'')   = '' then 'N' else 'Y' end mp상태	--MP comment 유무는 코멘트가 없으면 N, 있으면 Y
			FROM 사원_JointWork a

			INNER JOIN 사원마스터v hu on a.멘티사원코드 = hu.사원코드
			INNER JOIN F_ORG_TopDown(@점포코드) gr on hu.직상점포코드 = gr.점포코드  --조직별 검색시사용
			LEFT OUTER JOIN SY_HRCODE b1 on a.jw구분 = b1.cd_code and b1.cl_code = 'HU238'  --JointWork 구분(HU238) , 01:Mentee JointWork, 02:Mentor JointWork, 03:Role Play, 04:Sit Plan
			LEFT OUTER JOIN SY_HRCODE b2 on a.결과 = b2.cd_code and b2.cl_code = 'HU239'	--JointWork 결과처리, 01:신청중, 02:완료, 03:반려
			LEFT OUTER JOIN 사원마스터v hu2 on a.멘토사번 = hu2.사원코드
			LEFT OUTER JOIN 사원마스터v hu3 on a.MP사번 = hu3.사원코드

			WHERE 
				(
					--JointWork 등록관리 화면에서 검색조건으로서 신청일자(또는 JW일자) combo 컴포넌트 구분처리
					 CASE 
						WHEN @조회일자구분 = '신청'		THEN 신청일자 
						WHEN @조회일자구분 = 'jw'		THEN jw일자 
					 END
				 )
				BETWEEN @신청시작일자 AND @신청종료일자
				AND	ISNULL(HU2.사원코드,'') NOT IN ( '', 'ADMIN', '130001' )
				AND 멘티사원코드 LIKE ISNULL(@사원코드,'') + '%'
				AND b2.CD_CODE LIKE ISNULL(@조회구분,'') + '%'	--JointWork 등록관리 화면에서 검색조건인 조회구분에서 사용. (전체:'',신청자:'01')
				
			ORDER BY 신청일자,멘티사원명
		END

	
    --JointWork 조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


