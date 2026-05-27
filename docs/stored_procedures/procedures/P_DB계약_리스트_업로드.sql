 

-- =============================================
-- Author:	임준용
-- Create date: 2017.01.09
-- Description: 

-- select * from DB계약_리스트 where 사번 ='M213653'
-- =============================================
create PROCEDURE [dbo].[P_DB계약_리스트_업로드]
(
	@구분            varchar(5) = '' -- i:등록, u:수정, d:삭제, empu:리스트화면에서 수정
    ,@일련번호       varchar(20) = ''
    ,@업체코드       varchar(10) = '' -- 공통코드 = 06001, 롯데홈쇼핑
    ,@접수년월       varchar(6) = ''
    ,@접수회차       varchar(3) = ''
    ,@접수번호       varchar(30) = ''

    ,@지점명         varchar(80) = ''
    ,@담당자         varchar(80) = ''
    ,@사번           varchar(10) = ''
                    
    ,@고객명         varchar(100) = ''
    ,@고객연락처     varchar(30)  = ''
    ,@고객휴대폰     varchar(30)  = ''
    ,@업체지시일     varchar(30)  = ''
    ,@업체지시시각   varchar(30)  = ''
    ,@희망지역1      varchar(100) = ''
    ,@희망지역2      varchar(100) = ''
    ,@주소           varchar(300) = ''
                    
    ,@사용료         varchar(20) = '0'
    ,@고객상담유무   varchar(1) = 'F'
    ,@계약체결건수   varchar(20) = '0'
    ,@비고           varchar(100) = ''
                    
    ,@등록사원코드   varchar(10) = ''
    ,@수정사원코드   varchar(10) = ''
	,@선물신청상태   varchar(1)  = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare 
        @msg varchar(200)

    set @접수년월 = replace(@접수년월,'-','')
    set @고객연락처 = replace(@고객연락처,'-','')
    set @고객휴대폰 = replace(@고객휴대폰,'-','')
    set @업체지시일 = replace(@업체지시일,'-','')
    set @업체지시시각 = replace(@업체지시시각,':','')

    set @사용료 = case when @사용료 = '' then '0' else @사용료 end
    set @계약체결건수 = case when @계약체결건수 = '' then '0' else @계약체결건수 end

    set @고객상담유무 = case when @고객상담유무 = '' then 'F' else @고객상담유무 end
    
    if @구분 = 'i' and exists(
        select  'X'
        from    DB계약_리스트 (nolock)
        where   업체코드 = @업체코드
        and     접수년월 = @접수년월
        and     접수회차 = @접수회차
        and     접수번호 = @접수번호
    )
    begin
        set @msg = '[접수년월:'+@접수년월+', 접수회차:'+@접수회차+', 접수번호:'+@접수번호+'] 이미 등록된 자료입니다.'
        raiserror(@msg,16, 1, '', '', '')
        return
    end

    -- 등록
    if @구분 = 'i'
    begin
        if ISNUMERIC(@접수회차) <> 1
        begin
            set @msg = '[접수년월:'+@접수년월+', 접수회차:'+@접수회차+', 접수번호:'+@접수번호+'] 접수회차는 숫자만 입력가능합니다.'
            raiserror(@msg,16, 1, '', '', '')
            return
        end

        insert into DB계약_리스트(
            업체코드,접수년월,접수회차,접수번호,지점명         
            ,담당자,사번,고객명,고객연락처,고객휴대폰
            ,업체지시일,업체지시시각,희망지역1,희망지역2,주소
            ,사용료,고객상담유무,계약체결건수,비고,등록사원코드
            ,수정사원코드
        )values(
            @업체코드,@접수년월,@접수회차,@접수번호,@지점명         
            ,@담당자,@사번,@고객명,@고객연락처,@고객휴대폰
            ,@업체지시일,@업체지시시각,@희망지역1,@희망지역2,@주소
            ,@사용료,@고객상담유무,@계약체결건수,@비고,@등록사원코드
            ,@수정사원코드
        )
    end -- end of if

    -- 수정
    if @구분 = 'u'
    begin
	 
	    declare @PRE_선물신청상태 varchar(1), @PRE_처리완료일자 varchar(8) , @처리완료일자 varchar(8)

	    select @PRE_선물신청상태 = 선물신청상태 , @PRE_처리완료일자 = 처리완료일자 
        from    DB계약_리스트 as a
        where   일련번호 = @일련번호

		if ( @PRE_선물신청상태 <> @선물신청상태 and @선물신청상태 = 'E' )
		     set @처리완료일자 = convert(varchar(8),getdate(),112)
	    if  ( @PRE_선물신청상태 = @선물신청상태 and @선물신청상태 = 'E' )
		     set @처리완료일자 = @PRE_처리완료일자
		if  (@선물신청상태 <> 'E')
		     set @처리완료일자 = ''


        update  a
        set     a.지점명        = @지점명         
                ,a.담당자       = @담당자
                ,a.사번         = @사번
                ,a.고객명       = @고객명
                ,a.고객연락처   = @고객연락처
                ,a.고객휴대폰   = @고객휴대폰
                ,a.업체지시일   = @업체지시일
                ,a.업체지시시각 = @업체지시시각
                ,a.희망지역1    = @희망지역1
                ,a.희망지역2    = @희망지역2
                ,a.주소         = @주소
                ,a.사용료       = @사용료
                ,a.고객상담유무 = @고객상담유무
                ,a.계약체결건수 = @계약체결건수
                ,a.비고         = @비고
                ,a.수정사원코드 = @수정사원코드
                ,a.수정일자     = getdate()
			    ,a.선물신청상태 = @선물신청상태
				,a.처리완료일자 = @처리완료일자  -- case when (@PRE_선물신청상태 = @선물신청상태 and @선물신청상태 = 'E') then convert(varchar(8),getdate(),112) else a.처리완료일자 end
        from    DB계약_리스트 as a
        where   일련번호 = @일련번호
    end -- end of if

    -- 삭제
    if @구분 = 'd'
    begin
        delete  a
        from    DB계약_리스트 as a
        where   a.일련번호 = @일련번호
    end -- end of if

    -- 수정, 리스트화면
    if @구분 = 'empu'
    begin
        update  a
        set     a.고객상담유무  = @고객상담유무
                ,a.계약체결건수 = @계약체결건수
                ,a.비고         = @비고
                ,a.수정사원코드 = @수정사원코드
                ,a.수정일자     = getdate()
				,a.선물신청상태 = @선물신청상태
				,a.선물신청일자 = convert(varchar(8),getdate(),112)
        from    DB계약_리스트 as a
        where   일련번호 = @일련번호
    end -- end of if
END
