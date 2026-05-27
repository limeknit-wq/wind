-- =============================================
-- Author: 김종진
-- Create date: 2016.06.21
-- Description:	사원별 지급수수료 규정(유지)

-- exec P_PayEmpRateF_STD_사원지급율_표준_조회 '전체', '0000000001', '', '', '', '', ''
-- exec P_PayEmpRateF_STD_사원지급율_표준_조회 '현재', '0000000001', NULL, '', NULL, '', ''
-- exec P_PayEmpRateF_STD_사원지급율_표준_조회 '현재', '0000000057', NULL, '', NULL, '', ''

-- select * from 지급_유지규정_표준_사원
-- select * from 사원마스터v
-- =============================================
CREATE PROCEDURE [dbo].[P_PayEmpRateF_STD_사원지급율_표준_조회](
	@구분		 varchar(10) = '' -- 현재 / 전체 / 개별
	,@점포코드	 varchar(10) = ''
	,@사원코드	 varchar(10) = '' 	
	,@보험사구분 varchar(10) = ''
    ,@SEQ        varchar(10) = ''
	,@보종		 varchar(10) = ''	
    ,@직급명     varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @구분		= isnull(@구분, '')
	select @사원코드	= isnull(@사원코드, '')
	select @보험사구분	= isnull(@보험사구분, '')
	select @보종		= isnull(@보종, '')
	select @직급명		= isnull(@직급명, '')

    if @직급명 = ''
		select @직급명 = '%%'

	if @구분 = '현재'
	begin
		select  a.SEQ
				,org.점포코드,sw.본부 as 본부코드,sw.본부명
                ,isnull(sw.지사, '') as 지사코드,isnull(sw.지사명, '') as 지사명
                ,isnull(sw.지점, '') as 지점코드,isnull(sw.지점명, '') as 지점명
                ,isnull(sw.팀, '') as 팀코드,isnull(sw.팀명, '') as 팀명
                ,a.사원코드,sw.사원명,sw.직책 as 직책명
                ,a.보험사코드,s1.NM_CODE as 보험사명,a.보험사구분,s2.NM_CODE as 재직구분
                ,a.상품보종,a.납입시작,a.납입종료,a.납입주기,a.상품코드,a.상품명,a.지급기준
				,a.수수료직급,a.시작일자,a.종료일자,a.지급제한일자,convert(varchar(8), a.등록일자, 112) as 입력일자
				,a.총지급회차,a.총지급율,a.선지급월,a.연체,a.수금이관,a.보험보증,a.초회지급기준,a.조정율기준,ISNULL(a.보험사규정적용여부,'Y') AS 보험사규정적용여부,a.적립율
				,지급율01,지급율02,지급율03,지급율04,지급율05,지급율06,지급율07,지급율08,지급율09,지급율10,지급율11,지급율12
				,지급율13,지급율14,지급율15,지급율16,지급율17,지급율18,지급율19,지급율20,지급율21,지급율22,지급율23,지급율24
				,지급율25,지급율26,지급율27,지급율28,지급율29,지급율30,지급율31,지급율32,지급율33,지급율34,지급율35,지급율36
				,지급율37,지급율38,지급율39,지급율40,지급율41,지급율42,지급율43,지급율44,지급율45,지급율46,지급율47,지급율48
				,지급율49,지급율50,지급율51,지급율52,지급율53,지급율54,지급율55,지급율56,지급율57,지급율58,지급율59,지급율60
				,종료구분,구분
		from	지급_유지규정_표준_사원						as a (nolock)

				left outer join 사원마스터v					as sw (nolock)
				on a.사원코드 = sw.사원코드

				inner join F_ORG_TopDown(@점포코드)	as org
				on org.점포코드 = sw.직상점포코드

				left outer join SY_HRCODE					as s1 (nolock)
				on a.보험사코드 = s1.CD_CODE
				and s1.CL_CODE = 'IS01'

				left outer join SY_HRCODE					as s2 (nolock)
				on sw.재직구분 = s2.CD_CODE
				and s2.CL_CODE = 'HU202'
		where	convert(varchar(8),getdate(),112) between a.시작일자 and a.종료일자
		and		isnull(sw.직책코드, '')		like @직급명
		and		isnull(a.사원코드, '')		like @사원코드		+ '%'
		and		isnull(a.보험사구분, '')	like @보험사구분	+ '%'
		and		isnull(a.상품보종, '')		like @보종			+ '%'
		order by a.보험사코드,a.사원코드
	end -- end of if @구분 : '현재'

	else if @구분 = '전체'
	begin
		select  a.SEQ
				,org.점포코드,sw.본부 as 본부코드,sw.본부명
                ,isnull(sw.지사, '') as 지사코드,isnull(sw.지사명, '') as 지사명
                ,isnull(sw.지점, '') as 지점코드,isnull(sw.지점명, '') as 지점명
                ,isnull(sw.팀, '') as 팀코드,isnull(sw.팀명, '') as 팀명
                ,a.사원코드,sw.사원명,sw.직책 as 직책명
                ,a.보험사코드,s1.NM_CODE as 보험사명,a.보험사구분,s2.NM_CODE as 재직구분
                ,a.상품보종,a.납입시작,a.납입종료,a.납입주기,a.상품코드,a.상품명,a.지급기준
				,a.수수료직급,a.시작일자,a.종료일자,a.지급제한일자,convert(varchar(8), a.등록일자, 112) as 입력일자
				,a.총지급회차,a.총지급율,a.선지급월,a.연체,a.수금이관,a.보험보증,a.초회지급기준,a.조정율기준,ISNULL(a.보험사규정적용여부,'Y') AS 보험사규정적용여부,a.적립율
				,지급율01,지급율02,지급율03,지급율04,지급율05,지급율06,지급율07,지급율08,지급율09,지급율10,지급율11,지급율12
				,지급율13,지급율14,지급율15,지급율16,지급율17,지급율18,지급율19,지급율20,지급율21,지급율22,지급율23,지급율24
				,지급율25,지급율26,지급율27,지급율28,지급율29,지급율30,지급율31,지급율32,지급율33,지급율34,지급율35,지급율36
				,지급율37,지급율38,지급율39,지급율40,지급율41,지급율42,지급율43,지급율44,지급율45,지급율46,지급율47,지급율48
				,지급율49,지급율50,지급율51,지급율52,지급율53,지급율54,지급율55,지급율56,지급율57,지급율58,지급율59,지급율60
				,종료구분,구분
		from	지급_유지규정_표준_사원						as a (nolock)

				left outer join 사원마스터v					as sw (nolock)
				on a.사원코드 = sw.사원코드

				inner join F_ORG_TopDown(@점포코드)	as org
				on org.점포코드 = sw.직상점포코드

				left outer join SY_HRCODE					as s1 (nolock)
				on a.보험사코드 = s1.CD_CODE
				and s1.CL_CODE = 'IS01'

				left outer join SY_HRCODE					as s2 (nolock)
				on sw.재직구분 = s2.CD_CODE
				and s2.CL_CODE = 'HU202'
		where	isnull(sw.직책코드, '')		like @직급명
		and		isnull(a.사원코드, '')		like @사원코드		+ '%'
		and		isnull(a.보험사구분, '')	like @보험사구분	+ '%'
		and		isnull(a.상품보종, '')		like @보종			+ '%'
		order by a.보험사코드,a.사원코드,a.시작일자 desc
	end -- end of if @구분 : '전체'

	else
	begin
		select  a.SEQ
				,org.점포코드,sw.본부 as 본부코드,sw.본부명
                ,isnull(sw.지사, '') as 지사코드,isnull(sw.지사명, '') as 지사명
                ,isnull(sw.지점, '') as 지점코드,isnull(sw.지점명, '') as 지점명
                ,isnull(sw.팀, '') as 팀코드,isnull(sw.팀명, '') as 팀명
                ,a.사원코드,sw.사원명,sw.직책 as 직책명
                ,a.보험사코드,s1.NM_CODE as 보험사명,a.보험사구분,s2.NM_CODE as 재직구분
                ,a.상품보종,a.납입시작,a.납입종료,a.납입주기,a.상품코드,a.상품명,a.지급기준
				,a.수수료직급,a.시작일자,a.종료일자,a.지급제한일자,convert(varchar(8), a.등록일자, 112) as 입력일자
				,a.총지급회차,a.총지급율,a.선지급월,a.연체,a.수금이관,a.보험보증,a.초회지급기준,a.조정율기준,ISNULL(a.보험사규정적용여부,'Y') AS 보험사규정적용여부,a.적립율
				,지급율01,지급율02,지급율03,지급율04,지급율05,지급율06,지급율07,지급율08,지급율09,지급율10,지급율11,지급율12
				,지급율13,지급율14,지급율15,지급율16,지급율17,지급율18,지급율19,지급율20,지급율21,지급율22,지급율23,지급율24
				,지급율25,지급율26,지급율27,지급율28,지급율29,지급율30,지급율31,지급율32,지급율33,지급율34,지급율35,지급율36
				,지급율37,지급율38,지급율39,지급율40,지급율41,지급율42,지급율43,지급율44,지급율45,지급율46,지급율47,지급율48
				,지급율49,지급율50,지급율51,지급율52,지급율53,지급율54,지급율55,지급율56,지급율57,지급율58,지급율59,지급율60
				,종료구분,구분
		from	지급_유지규정_표준_사원						as a (nolock)

				left outer join 사원마스터v					as sw (nolock)
				on a.사원코드 = sw.사원코드

				inner join F_ORG_TopDown(@점포코드)	as org
				on org.점포코드 = sw.직상점포코드

				left outer join SY_HRCODE					as s1 (nolock)
				on a.보험사코드 = s1.CD_CODE
				and s1.CL_CODE = 'IS01'

				left outer join SY_HRCODE					as s2 (nolock)
				on sw.재직구분 = s2.CD_CODE
				and s2.CL_CODE = 'HU202'
		where	a.SEQ = @SEQ
	end -- end of if~else
END