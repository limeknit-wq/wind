
-- =============================================
-- Author: 임준용
-- Create date: 2020-06-12
-- Description: 점포 종료처리 시 사용, 하위조직일괄처리

-- P_조직_지점개설신청 에서 사용중, 지점종료 시 하위지점 일괄처리
-- =============================================
 CREATE proc [dbo].[P_OrgCmpPgm_점포폐쇄적용_하위일괄]
    @점포코드   varchar(10)=''
    ,@폐쇄일자  varchar(8) =''
    ,@개편사유  varchar(500) = ''
as
begin
    SET NOCOUNT ON;

    -- 폐쇄일자 체크
    if isdate(@폐쇄일자)=0 or @폐쇄일자='99991231'
     begin
        Raiserror(' 폐쇄일자가 정확하지 않습니다.  확인하세요!' ,16, -1, '', '', '')
        return -1 
    end
  
    --  과거일자와 현재일자만 입력 가능하게 해주세요.    (미래일자로 폐쇄시 안내문구 후 저장안되게)
    if @폐쇄일자 > convert(varchar(8),getdate(),112)
    begin
        Raiserror(' 폐쇄일자는 현재와 과거일자로만 적용됩니다.  확인하세요!' ,16, -1, '', '', '')
        return -1 
    end

    select  점포코드,조직구분코드
    into    #TMP_대상조직
    from    dbo.F_ORG_TopDown(@점포코드)
    where   isnull(폐쇄일자,'') in('','99991231') -- 운영중인 조직만
    
    /*
    -- 해당점포 하위에 살아있는 점포가 있으면,  처리불가
    if exists(
        select  'x'
        from    점포마스터v a(nolock)
        inner join
                F_ORG_TopDown(@점포코드) b
        on      a.직상점포코드 = b.점포코드 
        where   isnull(a.폐쇄일자,'') in ('99991231','') 
    ) begin
        Raiserror('해당조직 하위에 폐쇄안된 조직이 존재합니다. (조직 폐쇄처리 후 진행 하세요)!' ,16, -1, '', '', '')
        return -1 
    end
    */

    -- 해당점포 하위에 위촉사원이 있으면,  처리불가
    if exists(
        select  'x'
        from    사원마스터v as a(nolock)
        inner join
                #TMP_대상조직 as b
        on      a.직상점포코드 = b.점포코드 
        where   a.재직구분 in ('100','001') -- 재직,위촉
    ) begin
        Raiserror('해당조직 하위에 위촉/재직사원이 존재합니다. (해촉이나 조직이동후 폐쇄처리 하세요)!' ,16, -1, '', '', '')
        return -1 
    end -- End of if

    /*
    if @폐쇄일자 = '99991231' -- 다시 폐쇄에서 => 정상으로 
    begin
        update a
        set     폐쇄일자 = @폐쇄일자
                ,최종개편사유 = @개편사유
                ,사용여부 = 'T'
                ,화면표시여부 ='T'
        from    점포마스터 a 
        where   점포코드 = @점포코드 
    end -- End of if
    */

    -- 조직종료처리
    update  a
    set     폐쇄일자 = @폐쇄일자
            ,최종개편사유 = @개편사유
            ,사용여부 = 'F'
            , 화면표시여부 ='F'
    from    점포마스터 as a
    inner join
            #TMP_대상조직 as b
    on      a.점포코드 = b.점포코드

    -- 저점레벨 협회정보처리
    update  a
    set     a.협회폐쇄일 = @폐쇄일자
            ,a.협회등록유무 = 'F'
    from    점포마스터 as a
    inner join
            #TMP_대상조직 as b
    on      a.점포코드 = b.점포코드
    where   b.조직구분코드 = '04' -- 지점레벨
    
    -- 조직처리확인
    if exists(
        select  'X'
        from    dbo.F_ORG_TopDown(@점포코드)
        where   isnull(폐쇄일자,'') in('','99991231')
    )
    begin
        Raiserror('조직 폐쇄처리 실패' ,16, -1, '', '', '')
        return -1 
    end -- End of if

    /*
    update  a
    set     --a.종료년월 = left(@폐쇄일자,6),   -- 임시...막아놓을것..
                a.개편사유 = @개편사유
        from    점포변경이력 a
        where   a.점포코드 = @점포코드
        and     a.일련번호 = (
                                select  max(일련번호)
                                from    점포변경이력 b
                                where b.점포코드 = a.점포코드
                             )
    */
    update  a
    set     a.개편사유 = @개편사유
    from    점포변경이력 as a
    inner join (
        select  s1.점포코드
                ,max(s1.일련번호) as 일련번호
        from    점포변경이력 as s1 (nolock)
        inner join
                F_ORG_TopDown(@점포코드) as s2
        on      s1.점포코드 = s2.점포코드
        group by s1.점포코드
    ) as b
    on  a.점포코드 = b.점포코드
    and a.일련번호 = b.일련번호
end
