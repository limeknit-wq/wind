
  -- P_리스크_현장점검이력_조회 '0000000000','20211201','20220120','','','','','',''
  
  -- select * from 리스크_현장점검이력v 

  CREATE proc [dbo].[P_리스크_현장점검이력_조회]
  @점포코드          varchar(10) = '',
  @시작일자          varchar(8) = '',
  @종료일자          varchar(8) = '',
  @관련사원코드      varchar(10) = '',
  @검사종류          varchar(10) = '',
  @검사기관          varchar(10) = '',
  @진행상태_검사중   varchar(1) = '',
  @진행상태_검사완료 varchar(1) = '',
  @진행상태_개선요구 varchar(1) = ''
  as

  
  
set NoCount on


	set @시작일자 = left(@시작일자,6)+'01';
	set @종료일자 = CONVERT(varchar(8),dateadd(dd,-1,DATEADD(mm,1,left(@종료일자,6)+'01')),112);

  select a.* 
  into #현장점검이력
  from 리스크_현장점검이력v a  (nolock)
    inner join F_ORG_TopDown(@점포코드) b on a.대상_지점 = b.점포코드    
   where 이력등록일 between @시작일자 and @종료일자 
    and isnull(사원코드,'') like @관련사원코드 +'%'
	and isnull(검사종류,'') like @검사종류 +'%'
	and isnull(검사기관,'') like @검사기관 +'%'
  

  if @진행상태_검사중 = 'Y' or @진행상태_검사완료 = 'Y' or @진행상태_개선요구 = 'Y'
  begin
	if @진행상태_검사중 = 'N'
		delete from #현장점검이력 where 진행상태 = '01'
	if @진행상태_검사완료 = 'N'
		delete from #현장점검이력 where 진행상태 = '02'
	if @진행상태_개선요구 = 'N'
		delete from #현장점검이력 where 진행상태 = '03'
  end

  select * from #현장점검이력 order by 이력등록일 desc