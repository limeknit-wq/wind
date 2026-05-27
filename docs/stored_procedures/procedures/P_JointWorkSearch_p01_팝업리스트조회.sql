





-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-03-22
-- Description: JointWork 팝업 리스트 조회

-- exec P_JointWorkSearch_p01_팝업리스트조회 '','',''
-- ==================================================
CREATE PROCEDURE [dbo].[P_JointWorkSearch_p01_팝업리스트조회]
@멘티사원코드		AS VARCHAR(10)
,@JW구분			AS VARCHAR(3)	----JointWork 구분(HU238) , 01:Mentee JointWork, 02:Mentor JointWork, 03:Role Play, 04:Sit Plan
,@JW일자			AS VARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			--팝업 리스트 조회
			SELECT 
				일련번호														, CONVERT(VARCHAR(10), CONVERT(DATE,신청일자), 120) AS 신청일자			, hu.사원명 AS 멘티사원명				
				,멘티사원코드													, hu2.사원명 AS 멘토명													, 멘토사번									
				, CONVERT(VARCHAR(10), CONVERT(DATE,jw일자), 120) as JW일자		, jw구분 as JW구분														, jw.MP사번				
				, 상담요청내용													, 멘토코멘트															, 멘토코멘트일자			
				, MP코멘트														, MP코멘트일자															, 결과 
				, case 
					when(isnull(멘토코멘트,'') = ''			and 결과='01') then '신청중'	
					when(isnull(멘토코멘트,'') <> ''		and 결과='02') then '완료'		--Mentor가 등록관리에서 코멘트를 달고 승인 처리한 경우
					when(isnull(멘토코멘트,'') <> ''		and 결과='03') then '반려'		--Mentor가 등록관리에서 코멘트를 달고 반려 처리한 경우
				end mentor상태
				, case 
					when(isnull(MP코멘트,'') = ''		 and isnull(멘토코멘트,'') = '') then '신청중'

					--Mentor가 코멘트를 달면 결과 컬럼값이 (승인:02 또는 반려:03)으로 되지만 인트라넷 기존데이터중에 01 멘토코멘트가 있지만 결과01 인 경우가 있어 처리함 
					when(isnull(MP코멘트,'') = ''		 and (isnull(멘토코멘트,'') <> '' and 결과='01')) then '신청중'
					
					--멘토코멘트를 승인으로 처리하면 MP 상태는 신청중
					when(isnull(MP코멘트,'') = ''		 and (isnull(멘토코멘트,'') <> '' and 결과='02')) then '신청중'

					--멘토코멘트를 승인으로 처리하고 MP도 코멘트를 달았다면 완료
					when(isnull(MP코멘트,'') <> ''		 and (isnull(멘토코멘트,'') <> '' and 결과='02')) then '완료'

					--멘토코멘트를 반려로 처리하고 MP는 코멘트가 없다면 아무 상태가 아님.
					when(isnull(MP코멘트,'') = ''		 and (isnull(멘토코멘트,'') <> '' and 결과='03')) then '' 
				end mp상태	
				, 결과처리일자, jw.등록사원코드, jw.등록일자, jw.수정사원코드, jw.수정일자
			FROM 사원_JOINTWORK jw
			INNER JOIN 사원마스터V hu  on jw.멘티사원코드 = hu.사원코드		--Mentee, HU.사원명  == Mentee 사원명
			LEFT OUTER JOIN 사원마스터V hu2 on jw.멘토사번 = hu2.사원코드	--Mentor, HU2.사원명 == Mentor 사원명
			WHERE 
				멘티사원코드 = @멘티사원코드
				AND JW구분 = @JW구분	
				AND LEFT(JW일자,6) = @JW일자	--선택한 jw년월(LEFT(JW일자,6))에 jw한 일자 가져오기. 



		END ---팝업 리스트 조회 ------------------//끝

	
    --JointWork 조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


