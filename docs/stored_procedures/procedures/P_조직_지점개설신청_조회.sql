
-- =============================================
-- Author: 임준용
-- Create date: 2016-02-22
-- Description: 지점신청관리 조회

-- select * from 조직_지점개설신청

-- =============================================
CREATE PROCEDURE [dbo].[P_조직_지점개설신청_조회]
(
    @구분          varchar(20) = '' -- 개설,변경폐점
    ,@본부코드     varchar(10) = ''
    ,@지사코드     varchar(10) = ''
    ,@지점명       varchar(80) = ''
    ,@기간구분     varchar(20) = '' -- 신청차수,신청일자
    ,@신청년도     varchar(5) = ''
    ,@신청월도     varchar(5) = ''
    ,@신청회차     varchar(5) = ''
    ,@시작일자     varchar(8) = ''
    ,@종료일자     varchar(8) = ''
    ,@지점장코드   varchar(10) = ''
    ,@개설처리구분 varchar(5) = ''
    ,@개설처리상세 varchar(5) = ''
    ,@본사진행상태 varchar(2) = ''
    ,@등기진행상태 varchar(2) = ''
    ,@협회진행상태 varchar(2) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    if @기간구분 = '신청차수'
    begin
        set @시작일자 = ''
        set @종료일자 = ''
    end
    else
    begin
        set @신청년도 = ''
        set @신청월도 = ''
        set @신청회차 = ''
        set @시작일자 = left(@시작일자,6)+'01'
        set @종료일자 = left(@종료일자,6)+'31'
    end

    create table #tmp_기초(
        일련번호 int
        ,개설처리구분 varchar(5)
		,신청일자     varchar(8)
    )

    if @지점장코드 <> ''
    begin
        insert into #tmp_기초(일련번호,개설처리구분)
        select  일련번호,개설처리구분
        from    조직_지점개설신청 (nolock)
        where   신청일자 between @시작일자 and @종료일자
        and     지점장코드 = @지점장코드
        and     신청지점명 like case when @지점명 = '' then '%' else '%'+@지점명+'%' end
        and     개설처리상세 like @개설처리상세 + '%'
        and     본사진행상태 like @본사진행상태 + '%'
        and     등기진행상태 like @등기진행상태 + '%'
        and     협회진행상태 like @협회진행상태 + '%'
        union all
        select  일련번호,개설처리구분
        from    조직_지점개설신청 (nolock)
        where   신청년도 = @신청년도
        and     신청월도 = @신청월도
        and     신청회차 like @신청회차 + '%'
        and     지점장코드 = @지점장코드
        and     신청지점명 like case when @지점명 = '' then '%' else '%'+@지점명+'%' end
        and     개설처리상세 like @개설처리상세 + '%'
        and     본사진행상태 like @본사진행상태 + '%'
        and     등기진행상태 like @등기진행상태 + '%'
        and     협회진행상태 like @협회진행상태 + '%'
    end
    else
    begin
        insert into #tmp_기초(일련번호,개설처리구분,신청일자)
        select  일련번호,개설처리구분,신청일자
        from    조직_지점개설신청 (nolock)
        where   신청일자 between @시작일자 and @종료일자
        and     본부코드 like case when @본부코드 = '' then '%' else @본부코드 end
        and     지사코드 like case when @지사코드 = '' then '%' else @지사코드 end
        and     신청지점명 like case when @지점명 = '' then '%' else '%'+@지점명+'%' end
        and     개설처리상세 like @개설처리상세 + '%'
        and     본사진행상태 like @본사진행상태 + '%'
        and     등기진행상태 like @등기진행상태 + '%'
        and     협회진행상태 like @협회진행상태 + '%'
        union all
        select  일련번호,개설처리구분,신청일자
        from    조직_지점개설신청 (nolock)
        where   신청년도 = @신청년도
        and     신청월도 = @신청월도
        and     신청회차 like @신청회차 + '%'
        and     본부코드 like case when @본부코드 = '' then '%' else @본부코드 end
        and     지사코드 like case when @지사코드 = '' then '%' else @지사코드 end
        and     신청지점명 like case when @지점명 = '' then '%' else '%'+@지점명+'%' end
        and     개설처리상세 like @개설처리상세 + '%'
        and     본사진행상태 like @본사진행상태 + '%'
        and     등기진행상태 like @등기진행상태 + '%'
        and     협회진행상태 like @협회진행상태 + '%'
		order by 신청일자
    end

    if @구분 = '개설'
    begin
        delete from #tmp_기초 where 개설처리구분 <> '01'
    end

    if @구분 = '변경'
    begin
        delete from #tmp_기초 where 개설처리구분 <> '02'
    end

    if @구분 = '폐점'
    begin
        delete from #tmp_기초 where 개설처리구분 <> '03'
    end

    select  a.일련번호,b.신청년도,b.신청월도,b.신청회차,b.개설처리구분
            ,b.개설처리상세
            ,b.본부코드,c.점포명 as 본부명
            ,b.지사코드,d.점포명 as 지사명
            
            -- 신청정보
            ,b.신청지점코드,b.신청지점명,b.지점장코드,b.지점장명,b.주민번호
            ,b.전화번호,b.지점장휴대전화,b.우편번호,b.주소,b.상세주소
            ,b.지역,b.평수,b.지점장협회상태,b.FAX

            -- 변경전 정보 - 신청방식이 변경인 경우에만 해당
            ,b.변경전지점명,b.변경전지점장코드,b.변경전지점장명,b.변경전주민번호,b.변경전전화번호
            ,b.변경전지점장휴대전화,b.변경전우편번호,b.변경전주소,b.변경전상세주소,b.변경전지역,b.변경전평수
            ,b.변경전FAX

            ,b.신청일자,b.본사진행상태,b.본사진행상태변경일,b.등기진행상태
            ,b.등기진행상태변경일,b.협회진행상태,b.협회진행상태변경일,b.폐점일자,b.폐점사유,b.폐점사유상세
            ,b.파일명,b.파일경로,b.비고,b.협회등록코드,b.협회등록일
            ,'0' as CHK -- 화면단 체크박스
    from    #tmp_기초 as a
    inner join
            조직_지점개설신청 as b (nolock)
    on      a.일련번호 = b.일련번호
    inner join
            점포마스터 as c (nolock)
    on      b.본부코드 = c.점포코드
    inner join
            점포마스터 as d (nolock)
    on      b.지사코드 = d.점포코드
END