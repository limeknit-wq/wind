-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.09
-- Description:	사이버교육 신청
-- =============================================
CREATE PROCEDURE [dbo].[P_CyberLecturesRequest_사이버교육_조회]
@MOD			AS NVARCHAR(2)
,@시작일자		AS NVARCHAR(8)
,@종료일자		AS NVARCHAR(8)

-- 신청자정보
,@점포코드		AS NVARCHAR(10)
,@IDX			AS BIGINT

AS
BEGIN
	
	SET NOCOUNT ON;

    
	IF @MOD = 'M'	-- 교육일정 리스트
		BEGIN

			SELECT	CL.일련번호
					, CL.보험사코드
					, CL.교육과정
					, CL.신청대상자
					, CL.교육일자
					, CL.교육시작시간
					, CL.교육종료시간
					, CL.교육신청기간시작
					, CL.교육신청기간종료
					, CL.교육신청최대인원수
					, CL.교육내용
					, CL.교육장소 

			FROM	사원_사이버교육일정	CL
			
			WHERE	CL.교육일자 BETWEEN @시작일자 AND @종료일자
			
			ORDER BY CL.교육일자 DESC, CL.일련번호

		END

	ELSE IF @MOD = 'DT'	-- 신청자 정보
		BEGIN

			SELECT	  CH.교육일정게시판IDX  -- = 사원_사이버교육일정 : 일련번호
					, CH.일련번호

					, CH.신청일자

					, HM.본부명
					, HM.지사명
					, HM.지점명

					, CH.신청결과
					, CH.반영결과

					, CH.사원코드
					, HM.사원명
					, HM.직책

					, CH.연락처
					, CH.비고
					
					, CL.교육과정

			FROM	사원_사이버교육신청자정보				CH
					INNER JOIN	사원마스터V					HM	ON CH.사원코드 = HM.사원코드
					INNER JOIN	사원_사이버교육일정			CL	ON CH.교육일정게시판IDX = CL.일련번호
					INNER JOIN	F_ORG_TopDown(@점포코드)	CD	ON HM.점포코드 = CD.점포코드
					
			
			WHERE	CH.교육일정게시판IDX = @IDX
			
			ORDER BY CH.등록일자

		END

END

