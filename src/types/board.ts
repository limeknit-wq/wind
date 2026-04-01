export interface BoardPost {
  idx?: number;
  parentIDX?: number;
  parentSEQ?: number;
  parentLVL?: number;
  category?: string;
  usenotice?: number;
  gseq?: number;
  noticefrom?: string;
  noticeto?: string;
  useimportant?: number;
  noEmp?: string;
  title?: string;
  contents?: string;
  readlevel?: string;
  orgread?: string;
  replycount?: number;
  readcount?: number;
  filecount?: number;
  vote?: number;
  delyn?: number;
  movegbn?: number;
  sndBoardid?: string;
  orgBoardid?: string;
  orgIdx?: number;
  adminId?: string;
  menuIdx?: number;
  movieurl?: string;
  filedownyn?: number;
  regdate?: string;
  editdate?: string;
}

export interface BoardComment {
  seq?: number;
  boardId?: string;
  idx?: number;
  noEmp?: string;
  ipReg?: string;
  regdate?: string;
  comment?: string;
}

export interface ReplyComment {
  seq?: number;
  boardId?: string;
  idx?: number;
  grpNum?: number;
  grpDepth?: number;
  grpOrdNo?: number;
  grpParent?: number;
  noEmp?: string;
  comment?: string;
  regdate?: string;
  editdate?: string;
  nmKorname?: string;
  delYn?: number;
}

export interface BoardMenu {
  idx?: number;
  parentIDX?: number;
  parentSEQ?: number;
  parentLVL?: number;
  category?: string;
  usenotice?: number;
  gseq?: number;
  noticefrom?: string;
  noticeto?: string;
  useimportant?: number;
  noEmp?: string;
  title?: string;
  contents?: string;
  readlevel?: string;
  orgread?: string;
  replycount?: number;
  readcount?: number;
  filecount?: number;
  vote?: number;
  delyn?: number;
  movegbn?: number;
  sndBoardid?: string;
  orgBoardid?: string;
  orgIdx?: number;
  adminId?: string;
  menuIdx?: number;
  movieurl?: string;
  filedownyn?: number;
  regdate?: string;
  editdate?: string;
}
