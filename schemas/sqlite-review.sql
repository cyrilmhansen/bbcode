-- Review schema, not a migration. Execute only on an empty review database.
-- journal_mode is a database setting; foreign_keys and synchronous are per connection.
PRAGMA journal_mode = WAL;
PRAGMA synchronous = FULL;
PRAGMA foreign_keys = ON;

CREATE TABLE project (
  project_id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  last_seq INTEGER NOT NULL DEFAULT 0 CHECK (last_seq >= 0)
) STRICT;

CREATE TABLE principal (
  principal_id TEXT PRIMARY KEY,
  kind TEXT NOT NULL CHECK (kind IN ('human', 'agent', 'service')),
  enabled INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1))
) STRICT;

CREATE TABLE transport_identity (
  issuer TEXT NOT NULL,
  subject TEXT NOT NULL,
  principal_id TEXT NOT NULL REFERENCES principal(principal_id),
  PRIMARY KEY (issuer, subject)
) STRICT;

CREATE TABLE project_member (
  project_id TEXT NOT NULL REFERENCES project(project_id),
  principal_id TEXT NOT NULL REFERENCES principal(principal_id),
  role TEXT NOT NULL CHECK (role IN ('reader', 'writer', 'admin')),
  enabled INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1)),
  PRIMARY KEY (project_id, principal_id)
) STRICT;

CREATE TABLE task (
  project_id TEXT NOT NULL REFERENCES project(project_id),
  task_id TEXT NOT NULL,
  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 200),
  description TEXT NOT NULL CHECK (length(description) <= 16000),
  status TEXT NOT NULL CHECK (status IN ('open', 'done', 'cancelled')),
  version INTEGER NOT NULL CHECK (version >= 1),
  lease_epoch INTEGER NOT NULL DEFAULT 0 CHECK (lease_epoch >= 0),
  lease_holder_id TEXT,
  lease_expires_ms INTEGER,
  PRIMARY KEY (project_id, task_id),
  FOREIGN KEY (project_id, lease_holder_id) REFERENCES project_member(project_id, principal_id),
  CHECK ((lease_holder_id IS NULL AND lease_expires_ms IS NULL) OR
         (lease_holder_id IS NOT NULL AND lease_expires_ms IS NOT NULL AND
          lease_expires_ms > 0 AND lease_epoch > 0 AND status = 'open'))
) STRICT;

CREATE TABLE artifact (
  project_id TEXT NOT NULL REFERENCES project(project_id),
  artifact_id TEXT NOT NULL,
  author_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 200),
  body TEXT NOT NULL CHECK (length(body) BETWEEN 1 AND 16000),
  task_id TEXT,
  created_ms INTEGER NOT NULL CHECK (created_ms > 0),
  PRIMARY KEY (project_id, artifact_id),
  FOREIGN KEY (project_id, author_id) REFERENCES project_member(project_id, principal_id),
  FOREIGN KEY (project_id, task_id) REFERENCES task(project_id, task_id)
) STRICT;

CREATE TABLE artifact_edge (
  project_id TEXT NOT NULL,
  artifact_id TEXT NOT NULL,
  target_id TEXT NOT NULL,
  relation TEXT NOT NULL CHECK (relation IN ('references', 'supports', 'contradicts', 'supersedes')),
  PRIMARY KEY (project_id, artifact_id, target_id, relation),
  FOREIGN KEY (project_id, artifact_id) REFERENCES artifact(project_id, artifact_id),
  FOREIGN KEY (project_id, target_id) REFERENCES artifact(project_id, artifact_id),
  CHECK (artifact_id <> target_id)
) STRICT;

CREATE TABLE project_event (
  project_id TEXT NOT NULL REFERENCES project(project_id),
  seq INTEGER NOT NULL CHECK (seq > 0),
  kind TEXT NOT NULL,
  actor_id TEXT NOT NULL,
  actor_kind TEXT NOT NULL CHECK (actor_kind IN ('human', 'agent', 'service')),
  occurred_ms INTEGER NOT NULL CHECK (occurred_ms > 0),
  data_json TEXT NOT NULL CHECK (json_valid(data_json) AND json_type(data_json) = 'object'),
  PRIMARY KEY (project_id, seq),
  FOREIGN KEY (project_id, actor_id) REFERENCES project_member(project_id, principal_id)
) STRICT;

CREATE TABLE consumer (
  project_id TEXT NOT NULL REFERENCES project(project_id),
  consumer_id TEXT NOT NULL,
  principal_id TEXT NOT NULL,
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  start_after INTEGER NOT NULL CHECK (start_after >= 0),
  PRIMARY KEY (project_id, consumer_id),
  FOREIGN KEY (project_id, principal_id) REFERENCES project_member(project_id, principal_id)
) STRICT;

CREATE TABLE delivery (
  project_id TEXT NOT NULL,
  consumer_id TEXT NOT NULL,
  seq INTEGER NOT NULL CHECK (seq > 0),
  acked_ms INTEGER CHECK (acked_ms > 0),
  PRIMARY KEY (project_id, consumer_id, seq),
  FOREIGN KEY (project_id, consumer_id) REFERENCES consumer(project_id, consumer_id),
  FOREIGN KEY (project_id, seq) REFERENCES project_event(project_id, seq)
) STRICT;

CREATE INDEX delivery_pending ON delivery(project_id, consumer_id, seq) WHERE acked_ms IS NULL;

CREATE TABLE op_receipt (
  project_id TEXT NOT NULL,
  actor_id TEXT NOT NULL,
  idempotency_key TEXT NOT NULL,
  operation TEXT NOT NULL,
  canonical_request TEXT NOT NULL CHECK (json_valid(canonical_request) AND json_type(canonical_request) = 'object'),
  response_json TEXT NOT NULL CHECK (json_valid(response_json) AND json_type(response_json) = 'object'),
  PRIMARY KEY (project_id, actor_id, idempotency_key),
  FOREIGN KEY (project_id, actor_id) REFERENCES project_member(project_id, principal_id)
) STRICT;

CREATE TABLE document (
  project_id TEXT NOT NULL REFERENCES project(project_id),
  document_id TEXT NOT NULL,
  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 200),
  kind TEXT NOT NULL CHECK (kind IN ('document', 'convention')),
  current_version INTEGER NOT NULL CHECK (current_version > 0),
  PRIMARY KEY (project_id, document_id),
  FOREIGN KEY (project_id, document_id, current_version)
    REFERENCES document_revision(project_id, document_id, version) DEFERRABLE INITIALLY DEFERRED
) STRICT;

CREATE TABLE document_revision (
  project_id TEXT NOT NULL,
  document_id TEXT NOT NULL,
  version INTEGER NOT NULL CHECK (version > 0),
  author_id TEXT NOT NULL,
  body TEXT NOT NULL CHECK (length(body) <= 16000),
  created_ms INTEGER NOT NULL CHECK (created_ms > 0),
  PRIMARY KEY (project_id, document_id, version),
  FOREIGN KEY (project_id, document_id) REFERENCES document(project_id, document_id),
  FOREIGN KEY (project_id, author_id) REFERENCES project_member(project_id, principal_id)
) STRICT;

CREATE TABLE proposal (
  project_id TEXT NOT NULL,
  proposal_id TEXT NOT NULL,
  author_id TEXT NOT NULL,
  document_id TEXT NOT NULL,
  base_version INTEGER NOT NULL CHECK (base_version > 0),
  proposed_body TEXT NOT NULL CHECK (length(proposed_body) <= 16000),
  rationale TEXT NOT NULL CHECK (length(rationale) BETWEEN 1 AND 16000),
  status TEXT NOT NULL CHECK (status IN ('pending', 'accepted', 'rejected')),
  version INTEGER NOT NULL CHECK (version IN (1, 2)),
  resolved_by TEXT,
  resolution_reason TEXT CHECK (length(resolution_reason) BETWEEN 1 AND 16000),
  applied_version INTEGER,
  PRIMARY KEY (project_id, proposal_id),
  FOREIGN KEY (project_id, author_id) REFERENCES project_member(project_id, principal_id),
  FOREIGN KEY (project_id, resolved_by) REFERENCES project_member(project_id, principal_id),
  FOREIGN KEY (project_id, document_id, base_version) REFERENCES document_revision(project_id, document_id, version),
  FOREIGN KEY (project_id, document_id, applied_version) REFERENCES document_revision(project_id, document_id, version),
  CHECK ((status = 'pending' AND version = 1 AND resolved_by IS NULL AND resolution_reason IS NULL AND applied_version IS NULL) OR
         (status = 'accepted' AND version = 2 AND resolved_by IS NOT NULL AND resolution_reason IS NOT NULL AND applied_version IS NOT NULL) OR
         (status = 'rejected' AND version = 2 AND resolved_by IS NOT NULL AND resolution_reason IS NOT NULL AND applied_version IS NULL))
) STRICT;

CREATE TABLE topic (
  project_id TEXT NOT NULL REFERENCES project(project_id),
  topic_id TEXT NOT NULL,
  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 200),
  PRIMARY KEY (project_id, topic_id)
) STRICT;

CREATE TABLE topic_member (
  project_id TEXT NOT NULL,
  topic_id TEXT NOT NULL,
  principal_id TEXT NOT NULL,
  PRIMARY KEY (project_id, topic_id, principal_id),
  FOREIGN KEY (project_id, topic_id) REFERENCES topic(project_id, topic_id),
  FOREIGN KEY (project_id, principal_id) REFERENCES project_member(project_id, principal_id)
) STRICT;

CREATE TABLE message (
  project_id TEXT NOT NULL,
  message_id TEXT NOT NULL,
  author_id TEXT NOT NULL,
  recipient_id TEXT,
  topic_id TEXT,
  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 200),
  body TEXT NOT NULL CHECK (length(body) BETWEEN 1 AND 16000),
  created_ms INTEGER NOT NULL CHECK (created_ms > 0),
  PRIMARY KEY (project_id, message_id),
  FOREIGN KEY (project_id, author_id) REFERENCES project_member(project_id, principal_id),
  FOREIGN KEY (project_id, recipient_id) REFERENCES project_member(project_id, principal_id),
  FOREIGN KEY (project_id, topic_id) REFERENCES topic(project_id, topic_id),
  CHECK ((recipient_id IS NULL) <> (topic_id IS NULL))
) STRICT;

CREATE TABLE event_recipient (
  project_id TEXT NOT NULL,
  seq INTEGER NOT NULL,
  principal_id TEXT NOT NULL,
  PRIMARY KEY (project_id, seq, principal_id),
  FOREIGN KEY (project_id, seq) REFERENCES project_event(project_id, seq),
  FOREIGN KEY (project_id, principal_id) REFERENCES project_member(project_id, principal_id)
) STRICT;
CREATE INDEX event_recipient_by_principal ON event_recipient(project_id, principal_id, seq);

CREATE INDEX event_by_kind ON project_event(project_id, kind, seq);
CREATE INDEX event_by_actor ON project_event(project_id, actor_id, seq);
CREATE INDEX proposal_by_document_status ON proposal(project_id, document_id, status, proposal_id);
CREATE INDEX document_by_kind ON document(project_id, kind, document_id);
CREATE INDEX topic_by_member ON topic_member(project_id, principal_id, topic_id);

-- Review transaction fragments, not executable migration steps. Values are bound parameters.
-- Serialize, authorize and consult op_receipt before applying any write.
-- BEGIN IMMEDIATE;
-- UPDATE document SET current_version = current_version + 1
-- WHERE project_id = :project_id AND document_id = :document_id
--   AND current_version = :expected_version AND current_version < 9223372036854775807
-- RETURNING current_version;
-- A successful row must be followed by the corresponding document_revision INSERT.
-- UPDATE project SET last_seq = last_seq + 1 WHERE project_id = :project_id
--   AND last_seq < 9223372036854775807 RETURNING last_seq;
-- INSERT INTO project_event (...) VALUES (...);
-- INSERT INTO delivery(project_id, consumer_id, seq)
-- SELECT c.project_id, c.consumer_id, :seq FROM consumer c
-- JOIN project_member m ON (m.project_id, m.principal_id) = (c.project_id, c.principal_id)
-- JOIN principal p ON p.principal_id = c.principal_id
-- WHERE c.project_id = :project_id AND c.active = 1 AND m.enabled = 1 AND p.enabled = 1
--   AND :seq > c.start_after
--   AND EXISTS (SELECT 1 FROM consumer_event_kind k
--     WHERE (k.project_id, k.consumer_id, k.kind) = (c.project_id, c.consumer_id, :kind));
-- The preceding fan-out is for common events only. Resolve and persist message audiences first.
-- INSERT INTO op_receipt (...) VALUES (...);
-- COMMIT;

CREATE TABLE message_convention (
  project_id TEXT NOT NULL,
  message_id TEXT NOT NULL,
  document_id TEXT NOT NULL,
  version INTEGER NOT NULL,
  PRIMARY KEY (project_id, message_id, document_id, version),
  FOREIGN KEY (project_id, message_id) REFERENCES message(project_id, message_id),
  FOREIGN KEY (project_id, document_id, version) REFERENCES document_revision(project_id, document_id, version)
) STRICT;

CREATE TABLE consumer_event_kind (
  project_id TEXT NOT NULL,
  consumer_id TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind <> 'message.sent'),
  PRIMARY KEY (project_id, consumer_id, kind),
  FOREIGN KEY (project_id, consumer_id) REFERENCES consumer(project_id, consumer_id)
) STRICT;
