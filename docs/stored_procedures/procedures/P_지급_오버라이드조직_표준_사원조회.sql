-- =============================================
-- Author:		오종민
-- Create date: 2017.07.07
-- Description:	수수료오버라이드조직등록(표준)

-- exec P_지급_오버라이드조직_표준_사원조회 '현재',N'0000000003',N'',N'',N'',N'',NULL,N''
-- =============================================
CREATE PROCEDURE [dbo].[P_지급_오버라이드조직_표준_사원조회](
	@구분		varchar(10) = '' -- 현재 / 전체 / 개별
	, @사업단코드	varchar(10) = ''
	, @본부코드	varchar(10) = ''
	, @지점코드	varchar(10) = ''
	, @팀코드	varchar(10) = ''
	, @사원코드	varchar(10) = ''
    , @SEQ		varchar(10) = ''
    , @직급코드	varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n사업단코드		varchar(10)
		, @n본부코드	varchar(10)
		, @n지점코드	varchar(10)
		, @n팀코드		varchar(10)
		, @n사원코드	varchar(10)
		, @n직급코드	varchar(10)

	select @n사업단코드	= @사업단코드	+ '%'
	select @n본부코드	= @본부코드	+ '%'
	select @n지점코드	= @지점코드	+ '%'
	select @n팀코드		= @팀코드	+ '%'
    select @n사원코드	= @사원코드	+ '%'

    if isnull(@직급코드,'') = '' set @직급코드 = '%%';

	if @구분 = '현재'
	begin

		select  SEQ
				, convert(varchar(8), a.시스템일자, 112) as 입력일자
				, b.사업단 사업단코드, b.사업단명
				, b.본부 본부코드, b.본부명 본부명
                , isnull(b.지점, '') as 지점코드, isnull(b.지점명, '') as 지점명
                , isnull(b.센터,'') as 팀코드, isnull(b.센터명,'') as 팀명
                , a.사원코드, b.사원명, b.직책, b.재직여부 재직구분, a.시작일자, a.종료일자, a.보험사구분
				
				, a.관리자코드1 as 팀장사원번호,     m1.사원명 as 팀장사원명,     a.지급율1
				, a.관리자코드2 as 센터장사원번호,   m2.사원명 as 센터장사원명,   a.지급율2
				, a.관리자코드3 as 지점장사원번호,   m3.사원명 as 지점장사원명,   a.지급율3
				, a.관리자코드4 as 본부장사원번호,   m4.사원명 as 본부장사원명,   a.지급율4

				, a.관리자코드5,   m5.사원명 as 관리자코드5사원명,   a.지급율5
				, a.관리자코드6,   m6.사원명 as 관리자코드6사원명,   a.지급율6
				, a.관리자코드7,   m7.사원명 as 관리자코드7사원명,   a.지급율7

				--유지차
				, a.유치자사원코드  as 유치자사원번호,    m8.사원명  as 유치자사원명,    a.유치지급율
				, a.유치자사원코드2 as 유치자사원번호2,   m9.사원명  as 유치자사원명2,   a.유치지급율2
				, a.유치자사원코드3 as 유치자사원번호3,   m10.사원명 as 유치자사원명3,   a.유치지급율3
				, a.유치자사원코드4 as 유치자사원번호4,   m11.사원명 as 유치자사원명4,   a.유치지급율4
				, a.유치자사원코드5 as 유치자사원번호5,   m12.사원명 as 유치자사원명5,   a.유치지급율5

		from	지급_오버라이드조직_표준 as a (nolock)
				INNER JOIN 사원마스터V   as b (nolock) on a.사원코드 = b.사원코드
				LEFT OUTER JOIN 사원마스터 as m1 (nolock) on a.관리자코드1 = m1.사원코드
				LEFT OUTER JOIN 사원마스터 as m2 (nolock) on a.관리자코드2 = m2.사원코드
				LEFT OUTER JOIN 사원마스터 as m3 (nolock) on a.관리자코드3 = m3.사원코드
				LEFT OUTER JOIN 사원마스터 as m4 (nolock) on a.관리자코드4 = m4.사원코드
				LEFT OUTER JOIN 사원마스터 as m5 (nolock) on a.관리자코드5 = m5.사원코드

				LEFT OUTER JOIN 사원마스터 as m6 (nolock) on a.관리자코드6 = m6.사원코드
				LEFT OUTER JOIN 사원마스터 as m7 (nolock) on a.관리자코드7 = m7.사원코드

				LEFT OUTER JOIN 사원마스터 as m8 (nolock)  on a.유치자사원코드 = m8.사원코드
				LEFT OUTER JOIN 사원마스터 as m9 (nolock)  on a.유치자사원코드2= m9 .사원코드
				LEFT OUTER JOIN 사원마스터 as m10 (nolock) on a.유치자사원코드3= m10.사원코드
				LEFT OUTER JOIN 사원마스터 as m11 (nolock) on a.유치자사원코드4= m11.사원코드
				LEFT OUTER JOIN 사원마스터 as m12 (nolock) on a.유치자사원코드5= m12.사원코드

		where	convert(varchar(8),getdate(),112) between 시작일자 and 종료일자
		and		b.사업단 like @n사업단코드
		and		b.본부 like @n본부코드
		and		b.지점 like @n지점코드
		and		b.센터 like @n팀코드
        and		b.직책코드 like @직급코드
		and		a.사원코드 like @n사원코드
		order by a.사원코드


	end
	else if @구분 = '전체'
	begin

		select  SEQ
				, convert(varchar(8), a.시스템일자, 112) as 입력일자
				, b.사업단 사업단코드, b.사업단명
				, b.본부 본부코드, b.본부명 본부명
                , isnull(b.지점, '') as 지점코드, isnull(b.지점명, '') as 지점명
                , isnull(b.센터,'') as 팀코드, isnull(b.센터명,'') as 팀명
                , a.사원코드, b.사원명, b.직책, b.재직여부 재직구분, a.시작일자, a.종료일자, a.보험사구분
				
				, a.관리자코드1 as 팀장사원번호,     m1.사원명 as 팀장사원명,     a.지급율1
				, a.관리자코드2 as 센터장사원번호,   m2.사원명 as 센터장사원명,   a.지급율2
				, a.관리자코드3 as 지점장사원번호,   m3.사원명 as 지점장사원명,   a.지급율3
				, a.관리자코드4 as 본부장사원번호,   m4.사원명 as 본부장사원명,   a.지급율4

				, a.관리자코드5,   m5.사원명 as 관리자코드5사원명,   a.지급율5
				, a.관리자코드6,   m6.사원명 as 관리자코드6사원명,   a.지급율6
				, a.관리자코드7,   m7.사원명 as 관리자코드7사원명,   a.지급율7

				--유지차
				, a.유치자사원코드  as 유치자사원번호,    m8.사원명  as 유치자사원명,    a.유치지급율
				, a.유치자사원코드2 as 유치자사원번호2,   m9.사원명  as 유치자사원명2,   a.유치지급율2
				, a.유치자사원코드3 as 유치자사원번호3,   m10.사원명 as 유치자사원명3,   a.유치지급율3
				, a.유치자사원코드4 as 유치자사원번호4,   m11.사원명 as 유치자사원명4,   a.유치지급율4
				, a.유치자사원코드5 as 유치자사원번호5,   m12.사원명 as 유치자사원명5,   a.유치지급율5
		from	지급_오버라이드조직_표준 as a (nolock)
				INNER JOIN 사원마스터V   as b (nolock) on a.사원코드 = b.사원코드
				LEFT OUTER JOIN 사원마스터 as m1 (nolock) on a.관리자코드1 = m1.사원코드
				LEFT OUTER JOIN 사원마스터 as m2 (nolock) on a.관리자코드2 = m2.사원코드
				LEFT OUTER JOIN 사원마스터 as m3 (nolock) on a.관리자코드3 = m3.사원코드
				LEFT OUTER JOIN 사원마스터 as m4 (nolock) on a.관리자코드4 = m4.사원코드
				LEFT OUTER JOIN 사원마스터 as m5 (nolock) on a.관리자코드5 = m5.사원코드

				LEFT OUTER JOIN 사원마스터 as m6 (nolock) on a.관리자코드6 = m6.사원코드
				LEFT OUTER JOIN 사원마스터 as m7 (nolock) on a.관리자코드7 = m7.사원코드

				LEFT OUTER JOIN 사원마스터 as m8 (nolock)  on a.유치자사원코드 = m8.사원코드
				LEFT OUTER JOIN 사원마스터 as m9 (nolock)  on a.유치자사원코드2= m9 .사원코드
				LEFT OUTER JOIN 사원마스터 as m10 (nolock) on a.유치자사원코드3= m10.사원코드
				LEFT OUTER JOIN 사원마스터 as m11 (nolock) on a.유치자사원코드4= m11.사원코드
				LEFT OUTER JOIN 사원마스터 as m12 (nolock) on a.유치자사원코드5= m12.사원코드

		where	b.사업단 like @n사업단코드
		and		b.본부 like @n본부코드
		and		b.지점 like @n지점코드
		and		b.센터 like @n팀코드
        and		b.직책코드 like @직급코드
		and		a.사원코드 like @n사원코드
		order by a.사원코드, a.시작일자 desc

	end 
	else begin

		select  SEQ
				, convert(varchar(8), a.시스템일자, 112) as 입력일자
				, b.사업단 사업단코드, b.사업단명
				, b.본부 본부코드, b.본부명 본부명
                , isnull(b.지점, '') as 지점코드, isnull(b.지점명, '') as 지점명
                , isnull(b.센터,'') as 팀코드, isnull(b.센터명,'') as 팀명
                , a.사원코드, b.사원명, b.직책, b.재직여부 재직구분, a.시작일자, a.종료일자, a.보험사구분
				
				, a.관리자코드1 as 팀장사원번호,     m1.사원명 as 팀장사원명,     a.지급율1
				, a.관리자코드2 as 센터장사원번호,   m2.사원명 as 센터장사원명,   a.지급율2
				, a.관리자코드3 as 지점장사원번호,   m3.사원명 as 지점장사원명,   a.지급율3
				, a.관리자코드4 as 본부장사원번호,   m4.사원명 as 본부장사원명,   a.지급율4

				, a.관리자코드5,   m5.사원명 as 관리자코드5사원명,   a.지급율5
				, a.관리자코드6,   m6.사원명 as 관리자코드6사원명,   a.지급율6
				, a.관리자코드7,   m7.사원명 as 관리자코드7사원명,   a.지급율7

				--유지차
				, a.유치자사원코드  as 유치자사원번호,    m8.사원명  as 유치자사원명,    a.유치지급율
				, a.유치자사원코드2 as 유치자사원번호2,   m9.사원명  as 유치자사원명2,   a.유치지급율2
				, a.유치자사원코드3 as 유치자사원번호3,   m10.사원명 as 유치자사원명3,   a.유치지급율3
				, a.유치자사원코드4 as 유치자사원번호4,   m11.사원명 as 유치자사원명4,   a.유치지급율4
				, a.유치자사원코드5 as 유치자사원번호5,   m12.사원명 as 유치자사원명5,   a.유치지급율5
		from	지급_오버라이드조직_표준 as a (nolock)
				INNER JOIN 사원마스터V   as b (nolock) on a.사원코드 = b.사원코드
				LEFT OUTER JOIN 사원마스터 as m1 (nolock) on a.관리자코드1 = m1.사원코드
				LEFT OUTER JOIN 사원마스터 as m2 (nolock) on a.관리자코드2 = m2.사원코드
				LEFT OUTER JOIN 사원마스터 as m3 (nolock) on a.관리자코드3 = m3.사원코드
				LEFT OUTER JOIN 사원마스터 as m4 (nolock) on a.관리자코드4 = m4.사원코드
				LEFT OUTER JOIN 사원마스터 as m5 (nolock) on a.관리자코드5 = m5.사원코드

				LEFT OUTER JOIN 사원마스터 as m6 (nolock) on a.관리자코드6 = m6.사원코드
				LEFT OUTER JOIN 사원마스터 as m7 (nolock) on a.관리자코드7 = m7.사원코드

				LEFT OUTER JOIN 사원마스터 as m8 (nolock)  on a.유치자사원코드 = m8.사원코드
				LEFT OUTER JOIN 사원마스터 as m9 (nolock)  on a.유치자사원코드2= m9 .사원코드
				LEFT OUTER JOIN 사원마스터 as m10 (nolock) on a.유치자사원코드3= m10.사원코드
				LEFT OUTER JOIN 사원마스터 as m11 (nolock) on a.유치자사원코드4= m11.사원코드
				LEFT OUTER JOIN 사원마스터 as m12 (nolock) on a.유치자사원코드5= m12.사원코드
		where	a.SEQ = @SEQ

	end -- end of if~else
END
