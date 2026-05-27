 /*
   사용자메뉴에서 사용자 리스크 가져오기
   2016.09.21

 */
 -- P_AuthEmpPgm_사용자메뉴_사원리스트 '0000000010','','','','','T'
 
 -- P_AuthEmpPgm_사용자메뉴_사원리스트 '0000000001',NULL,NULL,N'00025',N'',N'F'
  
 CREATE proc [dbo].[P_AuthEmpPgm_사용자메뉴_사원리스트]
 @점포코드    nvarchar(10)='',
 @사원명      nvarchar(30)='',
 @사원코드    nvarchar(10)='',
 @직책코드    nvarchar(10)='',
 @권한코드    nvarchar(10)='',
 @퇴직여부    nvarchar(1)=''
 as

  set nocount on; 

select b.ID_USER, b.사원코드 NO_EMP,b.사원명 as NM_KORNAME,
       b.직급코드_new as CD_JOBRES,b.권한코드 as CD_AUTHORITY
  from F_ORG_TopDown_현시점(@점포코드) a, 사원마스터v b  
 where a.점포코드 =  b.직상점포코드  
   and b.사원명 like '%'+isnull(@사원명,'')+'%' 
   and b.사원코드 like '%'+isnull(@사원코드,'')+'%' 
   and b.직급코드_new like isnull(@직책코드,'') +'%' -- = case when isnull(@직책코드,'')='' then b.직책코드 else @직책코드 end
   and b.권한코드 like isnull(@권한코드,'') +'%' -- = case when isnull(@권한코드,'')='' then b.권한코드 else @권한코드 end
   and b.퇴직여부 = case when @퇴직여부 ='T' then b.퇴직여부 else 'F' end 
     
