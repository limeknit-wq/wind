

/*
   사용인코드 인사반영..
   업로드한 사용인코드중, 인사미반영건 반영하는 sp
   IC,Kim
   2017.08.24

   P_TBL_사원사용인코드_반영 '472542','M020353','130001'
*/
CREATE proc [dbo].[P_TBL_사원사용인코드_반영_백업_20251231]
    @SNO             varchar(10) = ''
    , @사원코드      varchar(10) = ''
    , @작업사원코드  varchar(10) =''
as
begin
    set nocount on;

    -- 2021.03.31 백지수과장 요청: 동일사용인코드위촉확인(오류코드=007)의 경우 사용인코드 중복 확인필요
    declare @n보험사코드    varchar(10)  = ''
            , @n사용인코드  varchar(50)  = ''
            , @nCnt         int          = 0
            , @n사원코드    varchar(10)  = ''
            , @nErrMsg      varchar(500) = ''
            , @n오류코드    varchar(10)  = '' -- 오류코드 변수 추가

    SELECT  @n보험사코드 = 보험사코드
            , @n사용인코드 = 사용인코드
            , @n사원코드 = 사원코드
            , @n오류코드 = 오류코드 -- 오류코드 추출
    FROM    TBL_사용인코드_업로드 (nolock)
    WHERE   SNO = @SNO

    ---- 2025.12.24 김범진 추가 : 오류코드 008 (동일보험사 사용중인 사용인코드 존재)일 경우 에러 처리
    --IF @n오류코드 = '008' AND isnull(@n사용인코드,'') <> ''
    --BEGIN
    --    SET @nErrMsg = '해당 사번(' + @사원코드 + ')은  이미 해당 보험사에 사용중인 사용인코드가 존재합니다. (오류 사용인코드 = ' + @n사용인코드 + ')'
    --    RAISERROR(@nErrMsg, 16, 1)
    --    RETURN
    --END

    if @n오류코드 = '007' AND isnull(@n사용인코드,'') <> ''
    begin
        -- 2024.07.10 유정목 수정 : COUNT > 1 -> COUNT >= 1
        select  @nCnt = count(*)
        from    사원_사용인코드 (nolock)
        where   사용인코드 = @n사용인코드
        and     보험사코드 = @n보험사코드
        group by 사용인코드
        having  count(*) >= 1

        -- 2024.07.10 유정목 수정 : COUNT > 1 -> COUNT >= 1
        if @nCnt >= 1
        begin
            select  top 1 @n사원코드 = 사원코드
            from    사원_사용인코드 (nolock)
            where   사용인코드 = @n사용인코드
            and     보험사코드 = @n보험사코드
            -- and      사원코드 <> @n사원코드 -- 2025.03.28 주석 : 같은 사번도 중복되면 안됨
            order by 사원코드

            set @nErrMsg = '사용인코드가 ' + convert(varchar(10),@nCnt) +'건 존재합니다. 중복 사원코드:' + @n사원코드

            RAISERROR(@nErrMsg,16, 1, '', '', '')
            RETURN
        end
    end

    if exists(
                select  1 
                from    TBL_사용인코드_업로드2v (nolock)
                where   SNO = @SNO 
                and     사원코드 = @사원코드 
                and     작업처리상태 = 'Y' 
                and     (사용인코드반영여부='N' or 오류코드 in ('004','006'))  ) 
    begin
        if not exists(   -- 사용인코드 => 사원번호, 보험사코드로 매칭되는건이 없으면, insert      
                        select  1 
                        from    사원_사용인코드 a (nolock)
		                inner join 
                                TBL_사용인코드_업로드2v b (nolock) 
                        on      a.사원코드 = b.사원코드 
                        and     a.보험사코드 = b.보험사코드 
                        and     a.사용인코드 = b.사용인코드 
                        and     b.SNO = @SNO
		                where   a.사원코드 = @사원코드 )
        begin
            insert 사원_사용인코드( 
                    사원코드, 보험사코드
                    , 위촉일자, 해촉일자
                    , 사용인코드
                    , 등록사원코드, 비고
                    , 대표코드여부
            ) 
            select  사원코드, 보험사코드
                    , (case 
                           when isdate(isnull(위촉일자,''))=1 then 위촉일자 
                           else convert(varchar(8),getdate(),112) 
                      end) AS 위촉일자
                    , -- 2021.02.01 손혜진 수정: 백지수과장 요청 - 이민희과장과 협의하여 퇴직자의 경우 해촉일자가 없으면 위촉일자로 해촉일자 셋팅
                      (case 
                           when isnull(해촉일자,'') in ('','99991231','29991231') and 재직구분 in ('퇴직','해촉') then 위촉일자 
                           when isnull(해촉일자,'') in ('','99991231','29991231') and 재직구분 not in ('퇴직','해촉') then '99991231'
                           else 해촉일자 
                       end) AS 해촉일자
                    , 사용인코드
                    , @작업사원코드
                    , '업로드 등록' -- 비고 : 재직구분,사용인코드반영여부
                    , 'F' -- 대표코드여부
            from    TBL_사용인코드_업로드2v a (nolock)
            where   SNO = @SNO
            and     작업처리상태 = 'Y' 
            and     사용인코드반영여부='N' 
            and     사원코드 = @사원코드 --'M020353'
            and     not exists(select 1 from 사원_사용인코드 (nolock) where 사원코드 = a.사원코드 and 보험사코드 = a.보험사코드 and 사용인코드 = a.사용인코드)
        end -- end of if
	    else 
        begin -- 기존코드 업데이트...
	        update  a 
            set     사용인코드 = b.사용인코드
                    , 위촉일자 = case 
                                    when isdate(isnull(b.위촉일자,''))=1 then b.위촉일자 
                                    else convert(varchar(8),getdate(),112) 
                                 end
                    , -- 2021.02.01 손혜진 수정: 백지수과장 요청 - 이민희과장과 협의하여 퇴직자의 경우 해촉일자가 없으면 위촉일자로 해촉일자 셋팅
                      해촉일자 =  case 
                                      when isnull(b.해촉일자,'') in ('','99991231','29991231') and 재직구분 in ('퇴직','해촉') then b.위촉일자 
                                      when isnull(b.해촉일자,'') in ('','99991231','29991231') and 재직구분 not in ('퇴직','해촉') then '99991231'
                                      else b.해촉일자 
                                  end 
                    , 수정사원코드   = @작업사원코드
                    , 비고 = 비고 + '  업로드 등록'
                    , 수정일자 = getdate()
            from    사원_사용인코드 a
            inner join 
                    TBL_사용인코드_업로드2v b (nolock)
            on      b.SNO = @SNO  
            and     a.사원코드 = b.사원코드 
            and     a.보험사코드 = b.보험사코드 
        end -- end of else
	    
        -- 상태 반영...
        update  a 
        set     인사등록여부 ='Y' 
                , 오류코드 = case 
                                 when isnull(오류코드,'') <> ''  then null 
                                 else a.오류코드 
                             end 
        from    TBL_사용인코드_업로드 a 
        where   SNO = @SNO
	
        /* 2021.02.01 손혜진 주석 : 사원마스터 위촉일자,해촉일자 사용 안함/ 사용인코드 업로드시 해촉일자 입력 안함
        -- 위촉일자 반영
        update a set  위촉일자 = (case when isnull(b.위촉일자,'') <> '' 
        and isdate(b.위촉일자)=1
        and isnull(a.위촉일자,'')='' then b.위촉일자 else a.위촉일자 end ),  -- 새로온 위촉일자를 등록...없으면..
        해촉일자 = (case when (isnull(b.해촉일자,'') not in ('','99991231','29991231') 
        and isdate(b.해촉일자) = 1 
        and isnull(a.해촉일자,'') ='99991231')
        then b.해촉일자 else a.해촉일자 end ), -- 새로운 해촉일자가 같지 않을때 반영...
        재직구분 = (case when (isnull(b.해촉일자,'') not in ('','99991231','29991231') 
        and isdate(b.해촉일자) = 1 
        and isnull(a.해촉일자,'') ='99991231') then '해촉' else a.재직구분 end) -- 해촉일자가 들어올때, 해촉처리.
        from 사원마스터 a 
        inner join TBL_사용인코드_업로드 b on a.사원코드 = b.사원코드 
        where b.SNO =  @SNO
        and b.사원코드 =  @사원코드
        */
    end
end