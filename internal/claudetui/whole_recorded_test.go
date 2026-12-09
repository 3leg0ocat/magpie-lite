package claudetui

import (
	"encoding/json"
	"io"
	"os"
	"path/filepath"
	"testing"
)

// TestWholeInRecorded: real Claude Code records of messages sent through
// the helper are judged as they were. Claude Code 2.1.340's, through
// magpie's own ConPTY, are whole: a message holding each character it
// takes out as showing nothing (invis), paste tags it escapes (inl, ml,
// tagdots, tagid, queuetag), C1 controls, images pasted as data and as
// paths, a queued message and a long one. 2.1.319's through Windows 10's
// own ConPTY lost parts of the message (#5205).
func TestWholeInRecorded(t *testing.T) {
	for _, c := range []struct {
		file  string
		whole bool
	}{
		{"invis-2.1.340", true},
		{"inl-2.1.340", true},
		{"ml-2.1.340", true},
		{"tagdots-2.1.340", true},
		{"tagid-2.1.340", true},
		{"queuetag-2.1.340", true},
		{"queue-2.1.340", true},
		{"c1-2.1.340", true},
		{"short2-2.1.340", true},
		{"mixed-2.1.340", true},
		{"pathlines-2.1.340", true},
		{"longpaths-2.1.340", true},
		{"long64-2.1.340", true},
		{"inl-system-2.1.319", false},
		{"ml-system-2.1.319", false},
		{"c1-system-2.1.319", false},
		{"longpaths-system-2.1.319", false},
		{"long64-system-2.1.319", false},
	} {
		t.Run(c.file, func(t *testing.T) {
			sent, images, said, taken := recorded(t, "whole-"+c.file+".json")
			if err := wholeIn(sent, images, said, taken); (err == nil) != c.whole {
				t.Fatalf("wholeIn = %v, want whole %v", err, c.whole)
			}
		})
	}
}

// recorded reads a record: the messages sent to the helper (images
// emptied), and the user and queue rows Claude Code's transcript held
// after them. The last message is pasted as send pastes it (an earlier one
// is still answered), and the rows after the earlier messages' own are
// read as the transcript's reader reads them.
func recorded(t *testing.T, file string) (sent string, images int, said []heardRow, taken []string) {
	b, err := os.ReadFile(filepath.Join("testdata", file))
	if err != nil {
		t.Fatal(err)
	}
	var d struct {
		Sent []json.RawMessage `json:"sent"`
		Rows []json.RawMessage `json:"rows"`
	}
	if err := json.Unmarshal(b, &d); err != nil {
		t.Fatal(err)
	}
	s := &shim{rowsCh: make(chan struct{}, 1), out: io.Discard, images: t.TempDir()}
	pieces, err := s.userPieces(d.Sent[len(d.Sent)-1])
	if err != nil {
		t.Fatal(err)
	}
	_, sent, images = pastes(pieces, len(d.Sent) > 1)
	tr := newTranslator(s)
	for _, r := range d.Rows {
		if s.said == nil && s.rows >= len(d.Sent)-1 {
			s.said = []heardRow{}
		}
		tr.row(r)
	}
	return sent, images, s.said, s.taken
}
