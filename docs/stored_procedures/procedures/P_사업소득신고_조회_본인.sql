
-- =============================================
-- Author:	임준용
-- Create date: 2017-12-04
-- Description:	사업소득신고 조회 - 본인것만

-- select * from Pay_사업소득신고V a where a.사원코드 = '130805'

-- exec P_사업소득신고_조회_본인 'LIST','130805','20170101','20171231','20170101'
-- exec P_사업소득신고_조회_본인 'REPORT_INFO','130805','20170101','20171231','20170101'
-- exec P_사업소득신고_조회_본인 'REPORT_LIST','130805','20170101','20171231','20170101'

-- exec P_사업소득신고_조회_본인 'REPORT_INFO','000557','20180101','20180101','20170101','0000000001'
-- exec P_사업소득신고_조회_본인 'REPORT_LIST','000557','20180101','20180101','20180101','0000000001'

-- exec P_사업소득신고_조회_본인 'REPORT_INFO','000002','20180101','20180101','20170101','0000000001'
-- exec P_사업소득신고_조회_본인 'REPORT_LIST','000002','20180101','20180101','20180101','0000000001'
-- =============================================
CREATE PROCEDURE [dbo].[P_사업소득신고_조회_본인]
(
    @구분      varchar(15) = ''
    ,@사원코드 varchar(20) = ''
    ,@시작일자 varchar(10) = ''
	,@종료일자 varchar(10) = ''
    ,@귀속년월 varchar(7)  = ''
	,@점포코드 varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@현재일자			VARCHAR(8) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@현재일			VARCHAR(2) = ''

    set @시작일자 = left(@시작일자,6)
    set @종료일자 = left(@종료일자,6)
    set @귀속년월 = left(@귀속년월,4)
	
	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)

	set @사원코드 = isnull(@사원코드,'')

    -- 리스트 화면 조회
    if @구분 = 'LIST'
    begin
         select  지급년월,지급년월 AS 귀속년월,지급일자,지급일자 as 영수일자 , '보험설계' 소득구분, case when 내외국인='내' then '내국인' else '외국인' end 내외국인구분
		        ,사원코드,사원명
                ,소득액,소득세,지방소득세,세액계,차인지급액
                ,세율,주민번호
                ,주소,a.본부명, a.지점명,a.팀명
				, 0 보증보험료
				, '' 실근무지	
				, 일련번호 
        from    Pay_사업소득신고V a
        where   a.사원코드 = @사원코드
        and     지급년월 between @시작일자 and @종료일자
		order by 지급년월 
        --and     left(귀속년월,4) = @귀속년월
    end -- End of if

	 -- 리스트 화면 조회
    if @구분 = 'LIST_ALL'
    begin
        select  지급년월,지급년월 AS 귀속년월,지급일자,지급일자 as 영수일자 , '보험설계' 소득구분, case when 내외국인='내' then '내국인' else '외국인' end 내외국인구분
		        ,사원코드,사원명
                ,소득액,소득세,지방소득세,세액계,차인지급액
                ,세율,주민번호
                ,주소,a.본부명, a.지점명,a.팀명
				, 0 보증보험료
				, '' 실근무지
				, 일련번호	
        from    Pay_사업소득신고V a		
		inner join F_ORG_TopDown(@점포코드) e on e.점포코드 = a.직상점포코드 
        where   a.사원코드 like @사원코드+'%'
        and     지급년월 between @시작일자 and @종료일자
		order by 지급년월 
        --and     left(귀속년월,4) = @귀속년월
    end -- End of if

    declare
        @str사업자등록번호 varchar(20)
        ,@str법인명        varchar(100)
        ,@str대표명        varchar(100)
        ,@str사업자주소    varchar(600)
        ,@str사원명        varchar(50)
        ,@str지급일자      varchar(20)

    -- 사업자정보
    select  @str사업자등록번호 = STR_RELATION1
	        ,@str법인명 = STR_RELATION2
		    ,@str대표명 = STR_RELATION3
		    ,@str사업자주소 = STR_RELATION4
    from    sy_hrcode (nolock)
    where   cl_code ='HU210'
    and     cd_code not in ('*')

    -- 지급일자(발급일자 표시용)
    select @str지급일자 = left(지급일자,4)+' 년 '+substring(지급일자,5,2)+' 월 '+right(지급일자,2)+' 일'
    from (
        select  max(지급일자) as 지급일자
        from    Pay_사업소득신고V (nolock)
        where   사원코드 = @사원코드
        and     지급년월 between @시작일자 and @종료일자
        and     left(지급년월,4) = @귀속년월
    ) as a	 

    -- 레포트 - 기본정보
    if @구분 = 'REPORT_INFO'
    begin
        -- 조회
        select  @귀속년월+' 년' as 귀속년도
                ,@str사업자등록번호 as 사업자등록번호
                ,@str법인명 as 법인명
                ,@str대표명 as 대표명
                ,'' as 사업자주민번호
                ,@str사업자주소 as 사업자주소
                ,사원코드
                ,사원명+'('+case when isnull(지점명,'') = '' then 본부명 else 지점명 end +')' as 사원명
                ,left(주민번호,6)+'-'+right(주민번호,7) as 사원주민번호
                ,현주소1 as 사원주소
                ,현주소2 as 사원주소_상세
                ,@str지급일자 as 지급일자
                ,case when 외국인여부 = 'T' then 'T' else 'F' end as 외국인여부
				,'T' AS 원천징수영수증
				,'T' AS 보관용여부
				, @현재년+'년   '+@현재월+'월   '+@현재일+'일' AS 현재_년월일	
        from    사원마스터v (nolock)
        where   사원코드 = @사원코드

    end -- End of if

    -- 레포트 - 사업소득리스트
    if @구분 = 'REPORT_LIST'
    begin
        select  -- 지급일자
                left(지급일자,4) as 지급_년
                ,substring(지급일자,5,2) as 지급_월
                ,right(지급일자,2) as 지급_일

                -- 귀속년월
                ,left(지급년월,4) as 귀속_년
                ,right(지급년월,2) as 귀속_월
                
                --,차인지급액 as 지급총액
                ,소득액 as 지급총액
                ,세율 + ' %' as 세율
                -- ,소득액
                ,소득세
                ,지방소득세
                ,세액계
				,사원명+'('+case when isnull(지점명,'') = '' then 본부명 else 지점명 end +')' as 사원명
				,@str지급일자 as 지급일자
				,@str법인명 as 법인명
                ,@str대표명 as 대표명
				, @현재년+'년   '+@현재월+'월   '+@현재일+' 일' AS 현재_년월일	
        from    Pay_사업소득신고V a
        where   a.사원코드 = @사원코드
        and     지급년월 between @시작일자 and @종료일자
        and     left(지급년월,4) = @귀속년월
		order by 지급년월 
    end -- End of if
END

--select top 1 * from Pay_사업소득신고V

--select *
--   from    Pay_사업소득신고V a
--        where   a.사원코드 = '000539'