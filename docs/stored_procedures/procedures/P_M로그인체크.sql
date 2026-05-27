
-- =============================================
-- Author: 임준용
-- Create date: 2019-05-08
-- Description:	모바일 - 로그인체크
-- =============================================
CREATE PROCEDURE [dbo].[P_M로그인체크]
(
    @사원코드        varchar(15)
    ,@비밀번호       varchar(50)
    ,@UUID           varchar(64)
    ,@자동로그인여부 varchar(1)
)
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @device_uuid  varchar(64)
        ,@push_userid varchar(64)
        ,@auto_login  varchar(1)
        ,@throw       varchar(1)

    set @device_uuid = ''
    set @push_userid = ''
    set @throw = 'N'

    select  top 1 @device_uuid = isnull(device_uuid, '')
            ,@push_userid = isnull(device_uuid, '')
            ,@auto_login = isnull(auto_login,'')
    from    m_userinfo_device (nolock)
    where   userid = @사원코드
    and     device_uuid = @UUID
    order by AUDIT_DTM desc

    -- 자동로그인 처리
    if @auto_login = 1 and @자동로그인여부 = 1
       and exists(select 'x' from SY_SYSUSER (nolock) where id_user = @사원코드)
    begin
        set @throw = 'Y'
    end

    -- 자동로그인이 아닌 경우 체크
    if @throw = 'N' and not exists(
        select  'x'
        from    SY_SYSUSER (nolock)
        where   id_user = @사원코드
        and     no_password =  hashbytes('SHA2_512',@비밀번호)
    ) begin
        select  'fail' as success
                ,'' as no_password
                ,'anony' as userid
                ,'로그인 정보가 잘못되었거나 기타 사유로 로그인 되지 못했습니다.' as return_msg
                ,'n' as return_device
                ,@push_userid as push_userid
        return
    end

    
    -- 자동로그인이 아닌 경우 체크
    if not exists(
        select  'X'
        from    사원마스터v (nolock)
        where   사원코드 = @사원코드
        and     isnull(재직구분명,'') in('위촉','재직')
    ) begin
        select  'fail' as success
                ,'' as no_password
                ,'anony' as userid
                ,'해촉/퇴사처리된 사원입니다.' as return_msg
                ,'n' as return_device
                ,@push_userid as push_userid
        return
    end

    if @device_uuid = ''
    begin
        select  'login' as success
                ,@비밀번호 as no_password
                ,@사원코드 as userid
                ,'login success' as return_msg
                ,'y' as return_device
                , @push_userid as push_userid
        
        return
    end

    update  m_userinfo_device
    set     login_info = ''
            , auto_login = ''
    where   device_uuid = @UUID
    or      userid = @사원코드 --개발완료후 적용해야함
        
    update  m_userinfo_device
    set     auto_login = @자동로그인여부
            ,login_info = 1
    where   device_uuid = @UUID
    and     userid = @사원코드 --개발완료후적용해야함

    select  'login' as success
            ,@비밀번호 as no_password
            ,@사원코드 as userid
            ,'login success' as return_msg
            ,'u' as return_device
            , @push_userid as push_userid
END