import assert from 'node:assert/strict';
import test from 'node:test';
import { validateSurveyAnswers, validateSurveyDefinition } from '../../server.ts';

const survey = {
  title: 'Community Needs',
  description: '',
  instructions: '',
  status: 'published',
  isAnonymous: true,
  targetAudience: 'Community members',
  startDate: '2026-01-01',
  endDate: '2026-12-31',
  questions: [
    { id: 'rating', title: 'Rate the activity', type: 'rating_scale', required: true },
    { id: 'sector', title: 'Choose a sector', type: 'single_choice', required: true, options: ['A', 'B'] },
    { id: 'notes', title: 'Additional feedback', type: 'text', required: false }
  ]
};

test('validates survey records before create and update', () => {
  assert.equal(validateSurveyDefinition(survey), null);
  assert.match(validateSurveyDefinition({ ...survey, endDate: '2026-02-30' }) || '', /date range/);
  assert.match(validateSurveyDefinition({
    ...survey,
    questions: [...survey.questions, survey.questions[0]]
  }) || '', /duplicate ID/);
  assert.match(validateSurveyDefinition({
    ...survey,
    questions: [{ ...survey.questions[1], options: ['Only one'] }]
  }) || '', /valid options/);
});

test('rejects missing required, unknown, and malformed survey answers', () => {
  assert.equal(validateSurveyAnswers(survey, null), 'Survey answers are required.');
  assert.match(validateSurveyAnswers(survey, { rating: 5 }) || '', /Choose a sector/);
  assert.match(validateSurveyAnswers(survey, { rating: 5, sector: 'Other' }) || '', /allowed option/);
  assert.match(validateSurveyAnswers(survey, { rating: 6, sector: 'A', extra: true }) || '', /unknown/);
  assert.equal(validateSurveyAnswers(survey, { rating: 4, sector: 'B', notes: 'Useful' }), null);
});
