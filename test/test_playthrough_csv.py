import runpy
import unittest
from pathlib import Path

tool = runpy.run_path(str(Path(__file__).resolve().parents[1] / 'bin/playthrough-csv'))
summarize = tool['summarize']


def attempt(*states, start=0):
    def state(move, animal):
        return dict(moves=move, board=['salt', 'semi', 'cup'], stars=0, progress={'three': 3}, **animal)

    return dict(
        id='a', startedAt='now', entry='start' if not start else 'resume',
        outcome='lost', build={'catalog': 'test'},
        level=dict(id='017', difficulty='normal', locked=False, previouslyCleared=False,
                   par=24, moveLimit=36, goals={'three': 4}),
        initial=state(start, states[0]),
        events=[dict(type='move', guided=False, state=state(move, animal))
                for move, animal in enumerate(states[1:], start + 1)],
    )


class PlaythroughSummaryTest(unittest.TestCase):
    def test_touch_samples_and_cancellations_do_not_change_summary(self):
        data = attempt({}, {})
        expected = summarize(data)
        self.assertEqual(list(tool['touch_rows'](data)), [])
        data['events'].append(dict(type='cancelled', reason='pointer', path=['A4'],
                                   touch=dict(samples='AAAAgAOAAFUBgAOA', multi=True)))
        self.assertEqual(summarize(data), expected)
        rows = list(tool['touch_rows'](data))
        self.assertEqual(rows[-1], ('a', '017', 1, 'cancelled', 'pointer', 'A4', '',
                                    True, 1, 85, 1.5, 3.5))

    def test_returns_interrupt_scoreless_runs_and_escape_can_leave_animal_away(self):
        puppy = {'puppy': 'B1'}
        row = summarize(attempt(puppy, puppy, {}, puppy, {}, puppy))
        self.assertEqual(row['companion'], 'puppy')
        self.assertEqual(row['companion_returns'], 2)
        self.assertTrue(row['companion_away'])
        self.assertEqual(row['longest_scoreless_run'], 1)
        self.assertEqual(row['remaining_goals'], '{"three":1}')

    def test_resumed_board_is_not_the_opening(self):
        row = summarize(attempt({}, {'serpents': 'A2'}, {}, start=8))
        self.assertIsNone(row['opening_salt'])
        self.assertEqual(row['companion'], 'serpents')
        self.assertEqual(row['companion_returns'], 1)
        self.assertFalse(row['companion_away'])

    def test_opening_counts_all_salt_stages_and_uses_recorded_quota(self):
        data = attempt({})
        data['level']['goals']['salt'] = 7
        data['initial']['progress']['salt'] = 0
        row = summarize(data)
        self.assertEqual(row['opening_salt'], 2)
        self.assertEqual(row['salt_goal'], 7)
        self.assertEqual(row['par'], 24)
        self.assertIsNone(row['companion_away'])


if __name__ == '__main__':
    unittest.main()
