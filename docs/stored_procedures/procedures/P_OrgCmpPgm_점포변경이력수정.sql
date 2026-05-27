 /*
   점포변경 이력 수정
   시작년월,종료년월,변경사유만 수정가능
   작업자 : IC,Kim
   작업일 : 2017.04.19
 */
CREATE proc [dbo].[P_OrgCmpPgm_점포변경이력수정]
  @구분      varchar(1) = 'u',
  @점포코드  varchar(10) = '',
  @일련번호  bigint = 0,
  @시작년월  varchar(6)='',
  @종료년월  varchar(6)='',
  @변경사유  varchar(200) = '',
  @작업사원코드 varchar(10)=''
  as

    set nocount on;
 
 if @구분 = 'u' begin
  -- /// 조직변경이력 생성
   update a
      set   시작년월     = @시작년월 
	      , 종료년월     = @종료년월
		  , 개편사유     = @변경사유
		  , 개편구분     = '개별수정'
		  , 수정사원코드 = @작업사원코드
		  , 수정일자     = getdate()
     from 점포변경이력 a
    where a.점포코드 = @점포코드
	  and a.일련번호 = @일련번호
 end

 if @구분 = 'd' begin
    delete a
	  from 점포변경이력 a
     where a.점포코드 = @점포코드
	   and a.일련번호 = @일련번호
 end
   