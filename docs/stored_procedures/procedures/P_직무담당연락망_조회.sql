-- =============================================
-- Author:		박지영
-- Create date: 2020.03.02
-- Description:	직무담당 연락망_조회

-- SELECT * FROM 점포_직무담당연락처
-- exec [dbo].[P_직무담당연락망_조회] '0000000000', '성명', '', '리치'

-- =============================================

CREATE PROCEDURE [dbo].[P_직무담당연락망_조회]
(
	@점포코드	VARCHAR(10) = ''
	, @구분		VARCHAR(30) = ''
	, @구분내용	VARCHAR(50) = ''
	, @지점명	VARCHAR(50) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	select  c.사업단명
			, c.본부명
			, c.지점명
			, case when isnull(c.센터명,'') = '' then c.팀명 else c.센터명 end AS 센터팀 
			, isnull(a.성명, '')	 as 성명	
			, isnull(a.휴대폰, '')	 as 휴대폰
			, isnull(a.전화번호, '') as 전화번호	
			, isnull(a.이메일, '')	 as 이메일
			, isnull(a.팩스, '')	 as 팩스
			, a.일련번호
			, a.점포코드
			, a.직책담당업무
			, a.비고
			, a.우편번호
			, a.주소
			, a.상세주소
			, a.등록사원코드
			, a.등록일자
			, a.수정사원코드
			, a.수정일자
	from 점포_직무담당연락처v a
	inner join 
			F_ORG_TopDown(@점포코드) b 
	on		b.점포코드 = a.점포코드
	inner join
			점포마스터v as c
	on		c.점포코드 = a.점포코드

	where 	case @구분
				when '성명' then a.성명
				when '휴대폰' then a.휴대폰
				when '전화번호' then a.전화번호
				when '이메일' then a.이메일
				when '팩스' then a.팩스
			end LIKE '%'+@구분내용+'%'
	and		isnull(c.지점명,'') like '%'+@지점명+'%'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

end