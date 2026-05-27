

 -- 신전산 MegaNet 반영 완료 
create procedure [dbo].[P_사원지급율수정]
	@사원코드		varchar(15)='',
	@수수료등급		varchar(5)='',
	@유지등급		varchar(5)='',
	@손보등급		varchar(5)='',
	@손보유지등급	varchar(5)='',
	@일반등급		varchar(5)='',
	@자동차등급		varchar(5)='',
	@적립등급		varchar(5)='',
	@수정자			varchar(15)=''
as

if isnull(@수수료등급,'')		= ''  select @수수료등급		= '0'
if isnull(@유지등급,'')		= ''  select @유지등급		= '0'
if isnull(@손보등급,'')		= ''  select @손보등급		= '0'
if isnull(@손보유지등급,'')	= ''  select @손보유지등급	= '0'
if isnull(@일반등급,'')		= ''  select @일반등급		= '0'
if isnull(@자동차등급,'')		= ''  select @자동차등급		= '0'
if isnull(@적립등급,'')		= ''  select @적립등급		= '0'

update a
   set 수수료등급	= @수수료등급,
       유지등급	= @유지등급,
	   손보등급	= @손보등급,
	   손보유지등급 = @손보유지등급,
	   일반등급	= @일반등급,
	   자동차등급	= @자동차등급,
	   적립등급	= @적립등급,
	   수정사원코드    = @수정자
  from 사원마스터$$ a (nolock)
 where 사원코드 = @사원코드

