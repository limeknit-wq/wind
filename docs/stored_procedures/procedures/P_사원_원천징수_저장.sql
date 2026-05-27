
-- =============================================
-- Author:		박지영
-- Create date: 2020-03-24
-- Description:	FC소득신고리스트_저장

-- select * from 사원_원천징수 where 일련번호 = '340574'
-- exec [dbo].[P_사원_원천징수_저장] '373645', '20200601','202006' , 'admin', '오원','9303091234567', '2', '2', '2', '2', 'admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_원천징수_저장]
(
   @구분		 varchar(5)	 = ''
 , @일련번호	 int = ''
 , @지급년월일   varchar(8)   = ''
 , @귀속년월	 varchar(8)	 = ''
 , @사원코드     varchar(20) = ''
 , @사원명       varchar(100) = ''
 , @주민등록번호 varchar(13) = ''
 , @과표		 varchar(13) = ''
 , @소득세		 varchar(13) = ''
 , @지방세		 varchar(13) = ''
 , @세액계		 varchar(13) = ''
 , @외국인구분   varchar(13) = ''
 , @수정사원코드 varchar(8) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'u'
	BEGIN
		SET @외국인구분 = CASE @외국인구분
							when '내' then 'k' -- 내국인
							when '외' then 'f' -- 외국인
							else @외국인구분
						  end
	
		UPDATE A
		SET 지급년월 = @지급년월일
			, 귀속년월 = @귀속년월
			, 사원코드 = @사원코드
			, 성명 = @사원명
			, 주민번호 = @주민등록번호
			, 과표 = @과표
			, 소득세= @소득세
			, 주민세 = @지방세
			, 세액계 = @세액계
			, 내외국인 = @외국인구분
			, 수정사원코드 = @수정사원코드
			, 수정일자 = GETDATE()
		from 사원_원천징수 as A
		where 일련번호 = @일련번호
	END; -- END OF @구분 = U

	IF @구분 = 'd'
	BEGIN
		DELETE A
		FROM   사원_원천징수 A
		WHERE  일련번호 = @일련번호
	END; -- END OF @구분 = d


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
end