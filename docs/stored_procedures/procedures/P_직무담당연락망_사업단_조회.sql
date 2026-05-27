
-- =============================================
-- Author:		박지영
-- Create date: 2020.03.03
-- Description:	직무담당 연락망_사업단_조회

-- SELECT * FROM 점포_직무담당사업단
-- select * from 점포_직무담당사업단v
-- exec [dbo].[P_직무담당연락망_사업단_조회] '0000000000', '성명', '', '리치'

-- 2021.05.13 백지수과장 요청: 사업단 전체 보이기
-- =============================================

CREATE PROCEDURE [dbo].[P_직무담당연락망_사업단_조회]
(
	@사업단코드			VARCHAR(10) = '' -- 사업단코드
	, @구분				VARCHAR(30) = ''
	, @구분내용			VARCHAR(50) = ''
	, @지점명			VARCHAR(50) = ''
	, @로그인사원코드	VARCHAR(10) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	select  a.사업단명
			, a.본부명
			, a.지점명
			, case when isnull(a.센터명,'') = '' then a.팀명 else a.센터명 end AS 센터팀 
			, isnull(a.사원명, '')	 as 성명	
			, isnull(a.재직구분명,'')as 재직구분
			, isnull(a.휴대폰, '')	 as 휴대폰
			, isnull(a.전화번호, '') as 전화번호	
			, isnull(a.이메일, '')	 as 이메일
			, isnull(a.팩스, '')	 as 팩스
			, a.직상점포코드
			, a.일련번호
			, a.담당사원코드
			, a.회계
			, a.인사
			, a.수수료
			, a.계약
			, a.민원
			, a.준법
			, a.보증
			, a.비고
			, a.등록사원코드
			, a.등록일자
			, a.수정사원코드
			, a.수정일자
	from 점포_직무담당사업단v as a
	where	a.사업단 like @사업단코드 +'%'
	and 	case @구분
				when '성명' then a.사원명
				when '휴대폰' then a.휴대폰
				when '전화번호' then a.전화번호
				when '이메일' then a.이메일
				when '팩스' then a.팩스
			end LIKE '%'+@구분내용+'%'
	and		a.지점명 like '%'+@지점명+'%'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

end