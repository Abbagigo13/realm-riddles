-- Immutable casual board: lower client-reported elapsed milliseconds rank first.
-- One result represents a completed timed run through all three lesson rooms.
INSERT INTO game_lb_boards
 (namespace,id,rules_version,direction,min_score,max_score,min_duration_ms,max_duration_ms,`open`)
VALUES
 ('production','fastest-three-rooms-v1','v1','asc',1000,1800000,1000,1800000,TRUE);
